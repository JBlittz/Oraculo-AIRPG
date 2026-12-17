import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/ai_model.dart';

/// Registro "só arquivo" para modelos cujo runtime ainda não foi ligado ao
/// app (hoje, o gerador de imagens). O arquivo é baixado, verificado por
/// SHA-256 e guardado; nenhum motor o carrega.
///
/// Quando a geração de imagens for implementada (Etapa 2, a partir da foto da
/// ficha), um provider de imagens substitui este registrador.
class StoredFileRegistrar implements ModelFileRegistrar {
  const StoredFileRegistrar(this.runtimeId);

  @override
  final String runtimeId;

  @override
  Future<void> registerModelFile(AIModel model, String filePath) async {}

  @override
  Future<void> unregisterModelFile(AIModel model, String filePath) async {}
}
