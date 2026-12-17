import 'dart:io';
import 'dart:typed_data';

import 'package:airpg/domain/services/model_file_services.dart';
import 'package:airpg/infrastructure/download/model_downloader.dart';
import 'package:flutter_test/flutter_test.dart';

/// Servidor local que imita a origem: redireciona `/resolve` para `/cdn` e
/// atende `Range` com 206 (a menos que [ignoreRange]).
class _Origin {
  _Origin(this.data);

  final Uint8List data;
  late HttpServer server;
  bool ignoreRange = false;
  int? reportedTotal;
  final rangesSeen = <String?>[];

  Uri get uri => Uri.parse('http://127.0.0.1:${server.port}/resolve/file');

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      if (req.uri.path.startsWith('/resolve')) {
        req.response
          ..statusCode = 302
          ..headers.set(HttpHeaders.locationHeader, '/cdn/file');
        await req.response.close();
        return;
      }
      final range = req.headers.value(HttpHeaders.rangeHeader);
      rangesSeen.add(range);
      final total = reportedTotal ?? data.length;
      var start = 0;
      if (range != null && !ignoreRange) {
        start = int.parse(RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!);
        req.response.statusCode = 206;
        req.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-${data.length - 1}/$total',
        );
      } else {
        req.response.statusCode = 200;
      }
      req.response.contentLength = data.length - start;
      req.response.add(data.sublist(start));
      await req.response.close();
    });
  }

  Future<void> stop() => server.close(force: true);
}

void main() {
  late Directory tmp;
  late _Origin origin;
  final data = Uint8List.fromList(List.generate(300000, (i) => i % 251));

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('dl_test');
    origin = _Origin(data);
    await origin.start();
  });

  tearDown(() async {
    await origin.stop();
    await tmp.delete(recursive: true);
  });

  File part() => File('${tmp.path}/model.litertlm.part');

  test('baixa o arquivo inteiro seguindo o redirecionamento', () async {
    await DioFileDownloader().download(
      uri: origin.uri,
      partFile: part(),
      expectedTotalBytes: data.length,
      cancellation: Cancellation(),
    );
    expect(await part().readAsBytes(), data);
    expect(origin.rangesSeen, [null]);
  });

  test('retoma um parcial reenviando Range após o redirecionamento', () async {
    await part().writeAsBytes(data.sublist(0, 120000));
    await DioFileDownloader().download(
      uri: origin.uri,
      partFile: part(),
      expectedTotalBytes: data.length,
      cancellation: Cancellation(),
    );
    expect(origin.rangesSeen, ['bytes=120000-']);
    expect(await part().readAsBytes(), data);
  });

  test('recomeça do zero se a origem ignora Range (200)', () async {
    origin.ignoreRange = true;
    await part().writeAsBytes(List<int>.filled(5000, 0));
    await DioFileDownloader().download(
      uri: origin.uri,
      partFile: part(),
      expectedTotalBytes: data.length,
      cancellation: Cancellation(),
    );
    expect(await part().readAsBytes(), data);
  });

  test('recusa arquivo remoto com tamanho diferente do catálogo', () async {
    await expectLater(
      DioFileDownloader().download(
        uri: origin.uri,
        partFile: part(),
        expectedTotalBytes: data.length + 1,
        cancellation: Cancellation(),
      ),
      throwsA(
        isA<DownloadException>().having(
          (e) => e.kind,
          'kind',
          DownloadErrorKind.sizeMismatch,
        ),
      ),
    );
  });

  test('conexão interrompida mantém o parcial para retomar', () async {
    // Servidor bruto: envia cabeçalhos completos e só parte do corpo, depois
    // derruba a conexão.
    final raw = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    raw.listen((socket) async {
      socket.write(
        'HTTP/1.1 200 OK\r\nContent-Length: ${data.length}\r\n'
        'Connection: close\r\n\r\n',
      );
      socket.add(data.sublist(0, 100000));
      await socket.flush();
      socket.destroy();
    });
    await expectLater(
      DioFileDownloader().download(
        uri: Uri.parse('http://127.0.0.1:${raw.port}/file'),
        partFile: part(),
        expectedTotalBytes: data.length,
        cancellation: Cancellation(),
      ),
      throwsA(
        isA<DownloadException>().having(
          (e) => e.kind,
          'kind',
          DownloadErrorKind.network,
        ),
      ),
    );
    await raw.close();
    final kept = await part().length();
    expect(kept, greaterThan(0));
    expect(await part().readAsBytes(), data.sublist(0, kept));

    // Retoma na origem normal, a partir do que foi mantido.
    await DioFileDownloader().download(
      uri: origin.uri,
      partFile: part(),
      expectedTotalBytes: data.length,
      cancellation: Cancellation(),
    );
    expect(origin.rangesSeen, ['bytes=$kept-']);
    expect(await part().readAsBytes(), data);
  });

  test('cancelamento antes de começar lança cancelled', () async {
    final c = Cancellation()..cancel();
    await expectLater(
      DioFileDownloader().download(
        uri: origin.uri,
        partFile: part(),
        expectedTotalBytes: data.length,
        cancellation: c,
      ),
      throwsA(
        isA<DownloadException>().having(
          (e) => e.kind,
          'kind',
          DownloadErrorKind.cancelled,
        ),
      ),
    );
  });

  test('cancelamento durante a transferência mantém o parcial', () async {
    // Servidor lento: envia o corpo em pedaços com pausas.
    final slow = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    slow.listen((req) async {
      req.response.contentLength = data.length;
      for (var i = 0; i < data.length; i += 10000) {
        req.response.add(data.sublist(i, (i + 10000).clamp(0, data.length)));
        await req.response.flush();
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      await req.response.close();
    });
    final c = Cancellation();
    Future<void>.delayed(const Duration(milliseconds: 300), c.cancel);
    await expectLater(
      DioFileDownloader().download(
        uri: Uri.parse('http://127.0.0.1:${slow.port}/f'),
        partFile: part(),
        expectedTotalBytes: data.length,
        cancellation: c,
      ),
      throwsA(
        isA<DownloadException>().having(
          (e) => e.kind,
          'kind',
          DownloadErrorKind.cancelled,
        ),
      ),
    );
    await slow.close(force: true);
    final kept = await part().length();
    expect(kept, greaterThan(0));
    expect(kept, lessThan(data.length));
  });

  test('parcial já completo não faz requisição', () async {
    await part().writeAsBytes(data);
    await DioFileDownloader().download(
      uri: origin.uri,
      partFile: part(),
      expectedTotalBytes: data.length,
      cancellation: Cancellation(),
    );
    expect(origin.rangesSeen, isEmpty);
  });
}
