import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../engine/skills.dart';
import '../widgets/motion.dart';

/// Cartão de rolagem pedida pelo Mestre. O jogador toca em "Rolar"; o número
/// do d20 troca aleatoriamente, como numa máquina de cassino, e então a
/// rolagem real é feita pelo motor de regras. A animação é só visual.
class RollCard extends StatefulWidget {
  const RollCard({super.key, required this.operation, required this.onRoll});

  /// `TESTE|Percepção|15`, `ATAQUE|Lobo`, `HABILIDADE|Bola de fogo|Lobo`.
  final String operation;

  /// Executa a rolagem de verdade (e some com o cartão).
  final Future<void> Function() onRoll;

  /// Título e detalhe mostrados no cartão.
  static ({String title, String detail}) describe(String operation) {
    final parts = operation.split('|');
    final name = parts.first;
    String arg(int i) => i + 1 < parts.length ? parts[i + 1].trim() : '';
    switch (name) {
      case 'TESTE':
        final skill = findSkill(arg(0));
        final cd = RegExp(r'\d+').firstMatch(arg(1))?.group(0);
        return (
          title: 'Teste de ${skill?.label ?? arg(0)}',
          detail: cd == null ? 'd20' : 'd20 · CD $cd',
        );
      case 'ATAQUE':
        return (title: 'Ataque', detail: arg(0).isEmpty ? 'd20' : arg(0));
      case 'HABILIDADE':
        return (
          title: arg(0).isEmpty ? 'Habilidade' : arg(0),
          detail: arg(1).isEmpty ? 'd20' : arg(1),
        );
      default:
        return (title: name, detail: 'd20');
    }
  }

  @override
  State<RollCard> createState() => _RollCardState();
}

class _RollCardState extends State<RollCard> {
  final _random = Random();
  Timer? _timer;
  int? _shown;
  bool _rolling = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _roll() async {
    if (_rolling) return;
    setState(() => _rolling = true);
    if (!Motion.reduced(context)) {
      // Números trocando cada vez mais devagar, como uma roleta.
      var delay = 50;
      var ticks = 0;
      final done = Completer<void>();
      void tick() {
        if (!mounted || ticks++ >= 12) {
          done.complete();
          return;
        }
        setState(() => _shown = 1 + _random.nextInt(20));
        delay += 12;
        _timer = Timer(Duration(milliseconds: delay), tick);
      }

      tick();
      await done.future;
    }
    if (!mounted) return;
    await widget.onRoll();
  }

  @override
  Widget build(BuildContext context) {
    final info = RollCard.describe(widget.operation);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.92,
          ),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.accent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  _shown?.toString() ?? 'd20',
                  style: TextStyle(
                    fontSize: _shown == null ? 15 : 24,
                    fontWeight: FontWeight.w700,
                    color: _shown == null
                        ? AppColors.textSecondary
                        : AppColors.accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      info.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      info.detail,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _rolling ? null : _roll,
                child: Text(_rolling ? 'Rolando…' : 'Rolar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
