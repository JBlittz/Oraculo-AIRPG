import 'dart:convert';

import 'package:dio/dio.dart';

import '../../domain/entities/ai_model.dart';
import '../../domain/services/model_file_services.dart';

/// Compara o SHA-256 do arquivo instalado com o publicado no ramo `main` do
/// repositório de origem, pela API pública do Hugging Face
/// (`/api/models/<repo>/tree/main`, campo `lfs.oid`).
class HuggingFaceUpdateSource implements ModelUpdateSource {
  HuggingFaceUpdateSource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );

  final Dio _dio;

  @override
  Future<UpdateCheckResult> check(AIModel model) async {
    final a = model.artifact;
    final dir = a.path.contains('/')
        ? a.path.substring(0, a.path.lastIndexOf('/'))
        : '';
    final uri = Uri.parse(
      'https://huggingface.co/api/models/${a.repository}/tree/main'
      '${dir.isEmpty ? '' : '/$dir'}',
    );
    try {
      final response = await _dio.getUri<Object?>(
        uri,
        options: Options(responseType: ResponseType.plain),
      );
      final body = response.data;
      final list = jsonDecode(body is String ? body : '$body');
      if (list is! List) return UpdateCheckResult.unknown;
      for (final entry in list) {
        if (entry is Map && entry['path'] == a.path) {
          final lfs = entry['lfs'];
          final oid = lfs is Map ? lfs['oid'] : null;
          if (oid is! String) return UpdateCheckResult.unknown;
          return oid.toLowerCase() == a.sha256
              ? UpdateCheckResult.upToDate
              : UpdateCheckResult.updateAvailable;
        }
      }
      return UpdateCheckResult.unknown;
    } catch (_) {
      return UpdateCheckResult.unknown;
    }
  }
}
