import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/ai_model.dart';
import '../../domain/entities/inference_settings.dart';
import '../../domain/repositories/model_repository.dart';
import '../models/model_installation_controller.dart';

/// Gerencia a única instância do modelo em memória: seleção, carregamento,
/// descarregamento e configurações de inferência.
///
/// Libera a memória automaticamente após [idleTimeout] sem uso e quando o app
/// fica em segundo plano por mais de [backgroundTimeout].
class ModelRuntimeController extends ChangeNotifier {
  ModelRuntimeController({
    required this._providers,
    required this._installations,
    required this._settingsRepository,
    this.idleTimeoutOverride,
    this.backgroundTimeoutOverride,
  }) {
    for (final p in _providers.values) {
      _subs.add(p.stateChanges.listen((_) => _onProviderState()));
    }
    _installations.addListener(notifyListeners);
    _installations.beforeRemove = (model) async {
      if (state.modelId == model.id) await unload();
    };
  }

  final Map<String, LocalAIProvider> _providers;
  final ModelInstallationController _installations;
  final SettingsRepository _settingsRepository;

  /// Substituem os tempos do modo de desempenho (usado em testes).
  final Duration? idleTimeoutOverride;
  final Duration? backgroundTimeoutOverride;

  Duration get idleTimeout =>
      idleTimeoutOverride ?? _settings.performanceMode.idleTimeout;
  Duration get backgroundTimeout =>
      backgroundTimeoutOverride ?? _settings.performanceMode.backgroundTimeout;

  final List<StreamSubscription<RuntimeState>> _subs = [];
  AppLifecycleListener? _lifecycle;
  Timer? _idleTimer;
  Timer? _backgroundTimer;

  InferenceSettings _settings = const InferenceSettings();
  String? _selectedModelId;
  Future<void>? _loading;

  /// Configurações efetivas: o teto de contexto do modelo ativo já aplicado.
  InferenceSettings get settings =>
      _settings.copyWith(contextCap: () => selectedModel?.maxContextTokens);

  /// Modelo escolhido para conversar (o recomendado, se nenhum foi escolhido).
  AIModel? get selectedModel {
    final installed = _installations.installedTextModels;
    for (final m in installed) {
      if (m.id == _selectedModelId) return m;
    }
    if (installed.isNotEmpty) return installed.first;
    return null;
  }

  LocalAIProvider? providerFor(AIModel model) => _providers[model.runtimeId];

  LocalAIProvider? get activeProvider {
    final m = selectedModel;
    return m == null ? null : providerFor(m);
  }

  RuntimeState get state =>
      activeProvider?.state ?? const RuntimeState.unloaded();

  bool get hasInstalledModel => selectedModel != null;

  InferenceCapabilities? get capabilities => activeProvider?.capabilities;

  Future<void> initialize() async {
    _settings = await _settingsRepository.loadInferenceSettings();
    _selectedModelId = await _settingsRepository.selectedModelId();
    _lifecycle = AppLifecycleListener(
      onHide: _onBackground,
      onShow: _onForeground,
    );
    notifyListeners();
  }

  Future<void> selectModel(AIModel model) async {
    if (_selectedModelId == model.id) return;
    final previous = activeProvider;
    _selectedModelId = model.id;
    await _settingsRepository.setSelectedModelId(model.id);
    await previous?.unload();
    notifyListeners();
  }

  /// Carrega o modelo selecionado, se ainda não estiver carregado.
  Future<void> ensureLoaded() {
    final pending = _loading;
    if (pending != null) return pending;
    final future = _load().whenComplete(() => _loading = null);
    _loading = future;
    return future;
  }

  Future<void> _load() async {
    final model = selectedModel;
    if (model == null) {
      throw const AiProviderException(
        AiErrorKind.notInstalled,
        'Nenhum modelo de texto instalado. Baixe um na tela de modelos.',
      );
    }
    final path = _installations.installedPathOf(model);
    if (path == null) {
      throw const AiProviderException(
        AiErrorKind.notInstalled,
        'O modelo ainda não foi instalado e verificado.',
      );
    }
    final provider = providerFor(model)!;
    await provider.load(
      ModelLoadRequest(model: model, filePath: path, settings: settings),
    );
    touch();
  }

  Future<void> unload() async {
    _idleTimer?.cancel();
    await activeProvider?.unload();
  }

  Future<void> updateSettings(InferenceSettings next) async {
    final reload = state.isReady && next.requiresReloadComparedTo(settings);
    _settings = next;
    // Atualiza a tela na hora; salvar no banco e recarregar vêm depois.
    notifyListeners();
    await _settingsRepository.saveInferenceSettings(next);
    if (reload) {
      await activeProvider?.unload();
      await ensureLoaded();
    }
  }

  /// Reinicia a contagem de ociosidade (chamado após cada uso).
  void touch() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleTimeout, () {
      if (state.status == RuntimeStatus.ready) unawaited(unload());
    });
  }

  void _onBackground() {
    _backgroundTimer?.cancel();
    _backgroundTimer = Timer(backgroundTimeout, () {
      if (state.status == RuntimeStatus.ready) unawaited(unload());
    });
  }

  void _onForeground() => _backgroundTimer?.cancel();

  void _onProviderState() {
    if (state.status == RuntimeStatus.generating) _idleTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _lifecycle?.dispose();
    _idleTimer?.cancel();
    _backgroundTimer?.cancel();
    _installations.removeListener(notifyListeners);
    super.dispose();
  }
}
