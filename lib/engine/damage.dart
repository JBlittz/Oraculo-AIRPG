/// Dano após a defesa do alvo: imunidade zera; caso contrário, subtrai a RD
/// (redução de dano), com mínimo de 1.
int damageAfterReduction(
  int rawDamage, {
  int damageReduction = 0,
  bool immune = false,
}) {
  if (immune) return 0;
  final reduced = rawDamage - damageReduction;
  return reduced < 1 ? 1 : reduced;
}
