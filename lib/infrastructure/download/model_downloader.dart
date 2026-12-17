import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../../domain/services/model_file_services.dart';

/// Baixa um arquivo grande para um arquivo `.part`, retomando de onde parou
/// quando o servidor aceita `Range` (resposta 206). Se a origem responder 200
/// a um pedido parcial, o download recomeça do zero.
///
/// Redirecionamentos são seguidos manualmente para que o cabeçalho `Range`
/// seja reenviado ao destino final (o Hugging Face redireciona para a CDN).
class DioFileDownloader implements FileDownloader {
  DioFileDownloader({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 60),
              followRedirects: false,
              responseType: ResponseType.stream,
              validateStatus: (_) => true,
            ),
          );

  final Dio _dio;
  static const int _maxRedirects = 8;

  @override
  Future<PendingDownload?> pendingFor(
    File partFile, {
    required int expectedTotalBytes,
  }) async => null;

  @override
  Future<void> discard(File partFile) async {}

  @override
  Future<void> download({
    required Uri uri,
    required File partFile,
    required int expectedTotalBytes,
    required Cancellation cancellation,
    void Function(DownloadProgress progress)? onProgress,
  }) async {
    final cancelToken = CancelToken();
    cancellation.onCancel(() {
      if (!cancelToken.isCancelled) cancelToken.cancel('cancelled');
    });
    return _download(
      uri: uri,
      partFile: partFile,
      expectedTotalBytes: expectedTotalBytes,
      cancelToken: cancelToken,
      onProgress: onProgress,
    );
  }

  Future<void> _download({
    required Uri uri,
    required File partFile,
    required int expectedTotalBytes,
    required CancelToken cancelToken,
    void Function(DownloadProgress progress)? onProgress,
  }) async {
    var existing = await partFile.exists() ? await partFile.length() : 0;
    if (existing > expectedTotalBytes) {
      await partFile.delete();
      existing = 0;
    }
    if (existing == expectedTotalBytes) {
      onProgress?.call(
        DownloadProgress(
          receivedBytes: existing,
          totalBytes: expectedTotalBytes,
        ),
      );
      return;
    }

    final response = await _open(uri, existing, cancelToken);
    final status = response.statusCode ?? 0;

    var offset = existing;
    if (status == 200) {
      offset = 0; // A origem ignorou o Range: recomeça.
    } else if (status == 206) {
      final start = _contentRangeStart(response.headers);
      if (start != existing) {
        await _drain(response);
        // Faixa inesperada: recomeça do zero para não corromper o arquivo.
        if (await partFile.exists()) await partFile.delete();
        return _download(
          uri: uri,
          partFile: partFile,
          expectedTotalBytes: expectedTotalBytes,
          cancelToken: cancelToken,
          onProgress: onProgress,
        );
      }
    } else if (status == 416 && existing > 0) {
      await _drain(response);
      // Faixa inválida: o parcial não corresponde ao arquivo remoto.
      await partFile.delete();
      return _download(
        uri: uri,
        partFile: partFile,
        expectedTotalBytes: expectedTotalBytes,
        cancelToken: cancelToken,
        onProgress: onProgress,
      );
    } else {
      await _drain(response);
      throw DownloadException(
        DownloadErrorKind.http,
        _httpMessage(status),
        status,
      );
    }

    final remoteLength = _remoteTotal(response.headers, status, offset);
    if (remoteLength != null && remoteLength != expectedTotalBytes) {
      await _drain(response);
      throw DownloadException(
        DownloadErrorKind.sizeMismatch,
        'O arquivo na origem tem tamanho diferente do esperado '
        '($remoteLength bytes, esperado $expectedTotalBytes). '
        'O download foi interrompido por segurança.',
      );
    }

    await partFile.parent.create(recursive: true);
    final raf = await partFile.open(
      mode: offset == 0 ? FileMode.write : FileMode.append,
    );
    var received = offset;
    final watch = Stopwatch()..start();
    var lastEmit = Duration.zero;
    var bytesAtLastEmit = received;
    try {
      if (offset == 0) await raf.truncate(0);
      await for (final chunk in response.data!.stream) {
        if (cancelToken.isCancelled) {
          throw const DownloadException(
            DownloadErrorKind.cancelled,
            'Download pausado.',
          );
        }
        await raf.writeFrom(chunk);
        received += chunk.length;
        if (received > expectedTotalBytes) {
          throw const DownloadException(
            DownloadErrorKind.sizeMismatch,
            'A origem enviou mais dados do que o esperado.',
          );
        }
        final now = watch.elapsed;
        if (now - lastEmit >= const Duration(milliseconds: 250)) {
          final dt = (now - lastEmit).inMicroseconds / 1e6;
          onProgress?.call(
            DownloadProgress(
              receivedBytes: received,
              totalBytes: expectedTotalBytes,
              bytesPerSecond: dt > 0 ? (received - bytesAtLastEmit) / dt : null,
            ),
          );
          lastEmit = now;
          bytesAtLastEmit = received;
        }
      }
      await raf.flush();
    } on DownloadException {
      rethrow;
    } on DioException catch (e) {
      throw _mapDio(e);
    } on FileSystemException catch (e) {
      throw _mapFs(e);
    } on SocketException catch (e) {
      throw DownloadException(
        DownloadErrorKind.network,
        'A conexão caiu durante o download. Você pode retomar depois.',
        e,
      );
    } on HttpException catch (e) {
      throw DownloadException(
        DownloadErrorKind.network,
        'A conexão foi interrompida durante o download. Você pode retomar.',
        e,
      );
    } finally {
      await raf.close();
    }

    onProgress?.call(
      DownloadProgress(receivedBytes: received, totalBytes: expectedTotalBytes),
    );
    if (received != expectedTotalBytes) {
      throw DownloadException(
        DownloadErrorKind.network,
        'O download terminou incompleto ($received de $expectedTotalBytes '
        'bytes). Toque em retomar para continuar.',
      );
    }
  }

  Future<Response<ResponseBody>> _open(
    Uri uri,
    int rangeStart,
    CancelToken cancelToken,
  ) async {
    var current = uri;
    for (var i = 0; i <= _maxRedirects; i++) {
      final Response<ResponseBody> response;
      try {
        response = await _dio.getUri<ResponseBody>(
          current,
          cancelToken: cancelToken,
          options: Options(
            headers: {
              if (rangeStart > 0) HttpHeaders.rangeHeader: 'bytes=$rangeStart-',
              HttpHeaders.acceptEncodingHeader: 'identity',
            },
          ),
        );
      } on DioException catch (e) {
        throw _mapDio(e);
      }
      final status = response.statusCode ?? 0;
      if (status >= 300 && status < 400) {
        final location = response.headers.value(HttpHeaders.locationHeader);
        await _drain(response);
        if (location == null) {
          throw const DownloadException(
            DownloadErrorKind.http,
            'A origem respondeu com um redirecionamento inválido.',
          );
        }
        current = current.resolve(location);
        continue;
      }
      return response;
    }
    throw const DownloadException(
      DownloadErrorKind.http,
      'Redirecionamentos demais ao acessar a origem do modelo.',
    );
  }

  static Future<void> _drain(Response<ResponseBody> response) async {
    try {
      await response.data?.stream.drain<void>();
    } catch (_) {}
  }

  static int? _contentRangeStart(Headers headers) {
    final value = headers.value(HttpHeaders.contentRangeHeader);
    if (value == null) return null;
    final match = RegExp(r'bytes\s+(\d+)-').firstMatch(value);
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  static int? _remoteTotal(Headers headers, int status, int offset) {
    if (status == 206) {
      final value = headers.value(HttpHeaders.contentRangeHeader);
      final match = value == null ? null : RegExp(r'/(\d+)$').firstMatch(value);
      return match == null ? null : int.tryParse(match.group(1)!);
    }
    final len = int.tryParse(
      headers.value(HttpHeaders.contentLengthHeader) ?? '',
    );
    return len;
  }

  static DownloadException _mapDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.cancel:
        return DownloadException(
          DownloadErrorKind.cancelled,
          'Download pausado.',
          e,
        );
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return DownloadException(
          DownloadErrorKind.timeout,
          'A conexão demorou demais para responder. Verifique a internet e '
          'retome o download.',
          e,
        );
      case DioExceptionType.connectionError:
        return DownloadException(
          DownloadErrorKind.network,
          'Sem conexão com a origem do modelo. Verifique a internet.',
          e,
        );
      default:
        if (e.error is FileSystemException) {
          return _mapFs(e.error! as FileSystemException);
        }
        return DownloadException(
          DownloadErrorKind.network,
          'Falha de rede durante o download. Você pode retomar.',
          e,
        );
    }
  }

  static DownloadException _mapFs(FileSystemException e) {
    // ENOSPC = 28 em Linux/Android e iOS/macOS.
    final full = e.osError?.errorCode == 28;
    return DownloadException(
      full ? DownloadErrorKind.storageFull : DownloadErrorKind.fileSystem,
      full
          ? 'O armazenamento do aparelho ficou cheio. Libere espaço e retome.'
          : 'Não foi possível gravar o arquivo do modelo.',
      e,
    );
  }

  static String _httpMessage(int status) => switch (status) {
    401 || 403 =>
      'A origem recusou o acesso ao arquivo (HTTP $status). O repositório '
          'pode ter passado a exigir autenticação.',
    404 => 'O arquivo do modelo não foi encontrado na origem (HTTP 404).',
    429 => 'A origem limitou os downloads (HTTP 429). Tente mais tarde.',
    >= 500 => 'A origem está com problemas (HTTP $status). Tente mais tarde.',
    _ => 'A origem respondeu com HTTP $status.',
  };
}
