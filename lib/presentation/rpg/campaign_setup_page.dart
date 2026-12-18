import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../app/theme.dart';
import '../../domain/entities/chat_session.dart';
import '../chat/chat_page.dart';

/// Tela só de carregamento: o app monta o mundo, a classe e os ajustes ao
/// jogador. O que a IA planeja não é mostrado. A criação continua em segundo
/// plano se o jogador sair; ao terminar, a tela abre o chat.
class CampaignSetupPage extends StatefulWidget {
  const CampaignSetupPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<CampaignSetupPage> createState() => _CampaignSetupPageState();
}

class _CampaignSetupPageState extends State<CampaignSetupPage> {
  bool _opened = false;
  Stream<List<ChatSession>>? _stream;

  static const _steps = [
    ('Mundo', 'Montando o mundo da campanha'),
    ('Classe', 'Preparando a ficha da classe'),
    ('Jogador', 'Adaptando a história ao personagem'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= AppScope.of(context).chatRepository.watchSessions();
  }

  void _openChat() {
    if (_opened || !mounted) return;
    _opened = true;
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ChatPage(sessionId: widget.sessionId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return StreamBuilder<List<ChatSession>>(
      stream: _stream,
      builder: (context, snap) {
        ChatSession? session;
        for (final s in snap.data ?? const <ChatSession>[]) {
          if (s.id == widget.sessionId) session = s;
        }
        if (session != null && session.isReady) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _openChat());
        }
        final failed = session?.setupStatus == SetupStatus.failed;
        final step = session?.setupStep ?? 0;
        return Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Icon(
                    failed
                        ? Icons.error_outline_rounded
                        : Icons.auto_awesome_rounded,
                    size: 44,
                    color: failed ? AppColors.danger : AppColors.accent,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    failed
                        ? 'A criação não terminou'
                        : 'Criando mundo e ficha personalizados',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 28),
                  for (var i = 0; i < _steps.length; i++)
                    _StepRow(
                      title: _steps[i].$1,
                      subtitle: _steps[i].$2,
                      state: failed
                          ? _StepState.pending
                          : i < step
                          ? _StepState.done
                          : i == step
                          ? _StepState.active
                          : _StepState.pending,
                    ),
                  const SizedBox(height: 20),
                  if (failed) ...[
                    Text(
                      session?.setupError ?? 'Erro desconhecido.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          unawaited(deps.campaigns.retry(widget.sessionId)),
                      child: const Text('Tentar de novo'),
                    ),
                  ] else
                    const Text(
                      'Pode sair desta tela: a criação continua e a campanha '
                      'aparece nas aventuras recentes quando estiver pronta.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

enum _StepState { pending, active, done }

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.title,
    required this.subtitle,
    required this.state,
  });

  final String title;
  final String subtitle;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final muted = state == _StepState.pending;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            height: 26,
            child: switch (state) {
              _StepState.done => const Icon(
                Icons.check_circle_rounded,
                color: AppColors.accent,
              ),
              _StepState.active => const Padding(
                padding: EdgeInsets.all(3),
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              _StepState.pending => const Icon(
                Icons.radio_button_unchecked_rounded,
                color: AppColors.textSecondary,
              ),
            },
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: muted ? AppColors.textSecondary : null,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
