import 'dart:async';
import 'dart:typed_data';

import 'package:llamadart/llamadart.dart';

import '../../domain/ai/image_generator.dart';

/// Geração de imagens com stable-diffusion.cpp, pelo pacote `llamadart`.
/// É o único arquivo do app que importa esse pacote.
///
/// O modelo é carregado a cada imagem e descarregado em seguida: a RAM volta
/// ao Mestre assim que a imagem fica pronta. Receita do SDXS (documentada
/// pelo pacote): 512×512, 1 passo, guidance 1.
class LlamadartImageGenerator implements ImageGenerator {
  ImageGenerationTask? _task;
  bool _busy = false;

  @override
  Future<Uint8List> generate({
    required String modelPath,
    required String prompt,
    int? seed,
    void Function(double? fraction)? onProgress,
  }) async {
    if (_busy) {
      throw const ImageGenerationFailure('Já há uma imagem sendo gerada.');
    }
    _busy = true;
    ImageGenerationEngine? engine;
    try {
      final runtime = await ImageGenerationEngine.checkRuntime();
      if (!runtime.isSupported) {
        throw ImageGenerationFailure(
          runtime.unsupportedReason ??
              'Este aparelho não suporta a geração de imagens.',
        );
      }
      onProgress?.call(null);
      engine = await ImageGenerationEngine.load(
        ImageGenerationModel(ModelSource.path(modelPath)),
      );
      final task = await engine.generate(
        ImageGenerationRequest(
          prompt: prompt,
          width: 512,
          height: 512,
          steps: 1,
          guidanceScale: 1,
          seed: seed,
        ),
      );
      _task = task;
      final sub = task.events.listen((event) {
        if (event is ImageGenerationProgressEvent && event.steps > 0) {
          onProgress?.call((event.step / event.steps).clamp(0.0, 1.0));
        }
      });
      try {
        final result = await task.result;
        return result.images.first.toPng();
      } finally {
        await sub.cancel();
      }
    } on ImageGenerationFailure {
      rethrow;
    } on LlamaImageMemoryException catch (e) {
      throw ImageGenerationFailure(
        'Memória insuficiente para gerar a imagem. Feche outros apps e tente '
        'de novo.',
        e,
      );
    } on LlamaStateException catch (e) {
      throw ImageGenerationFailure('A geração da imagem foi interrompida.', e);
    } on LlamaUnsupportedException catch (e) {
      throw ImageGenerationFailure(
        'Este aparelho não suporta a geração de imagens.',
        e,
      );
    } catch (e) {
      throw ImageGenerationFailure('Não foi possível gerar a imagem.', e);
    } finally {
      _task = null;
      _busy = false;
      try {
        await engine?.dispose();
      } catch (_) {}
    }
  }

  @override
  Future<void> cancel() async => _task?.cancel();
}
