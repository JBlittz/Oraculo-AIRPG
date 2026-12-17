import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/model_installation.dart';

Color installColor(InstallStatus s) => switch (s) {
  InstallStatus.installed => AppColors.success,
  InstallStatus.error => AppColors.danger,
  InstallStatus.notInstalled => AppColors.textSecondary,
  InstallStatus.paused => AppColors.warning,
  _ => AppColors.accent,
};

String runtimeLabel(RuntimeState s) => switch (s.status) {
  RuntimeStatus.unloaded => 'Não carregado',
  RuntimeStatus.loading => 'Carregando na memória…',
  RuntimeStatus.ready =>
    'Na memória${s.activeBackend != null ? ' (${s.activeBackend!.toUpperCase()})' : ''}',
  RuntimeStatus.generating => 'Gerando resposta…',
  RuntimeStatus.unloading => 'Liberando memória…',
  RuntimeStatus.error => 'Erro ao carregar',
};

Color runtimeColor(RuntimeState s) => switch (s.status) {
  RuntimeStatus.ready || RuntimeStatus.generating => AppColors.success,
  RuntimeStatus.error => AppColors.danger,
  RuntimeStatus.unloaded => AppColors.textSecondary,
  _ => AppColors.accent,
};
