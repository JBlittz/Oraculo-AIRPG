/// Dano após a defesa do alvo, na ordem das regras do sistema:
/// bruto ≤ 0 não causa dano; imunidade zera; vulnerabilidade dobra o dano
/// bruto ANTES da RD; por fim `max(1, dano − RD)` (a RD nunca zera um dano).
int damageAfterReduction(
  int rawDamage, {
  int damageReduction = 0,
  bool immune = false,
  bool vulnerable = false,
}) {
  if (rawDamage <= 0) return 0;
  if (immune) return 0;
  final effective = vulnerable ? rawDamage * 2 : rawDamage;
  final reduction = damageReduction < 0 ? 0 : damageReduction;
  final result = effective - reduction;
  return result < 1 ? 1 : result;
}

/// Golpe devastador: o dano que passou de 0 PV é pelo menos metade dos PV
/// máximos. Permite à história narrar morte instantânea.
bool isDevastatingBlow({
  required int damageDealt,
  required int hpBefore,
  required int maxHp,
}) {
  final excess = damageDealt - hpBefore;
  return excess > 0 && excess * 2 >= maxHp;
}
