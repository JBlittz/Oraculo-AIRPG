String formatBytes(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1000 && unit < units.length - 1) {
    value /= 1000;
    unit++;
  }
  final digits = unit >= 3 ? 2 : (unit == 0 ? 0 : 1);
  return '${value.toStringAsFixed(digits).replaceAll('.', ',')} ${units[unit]}';
}

String formatDuration(Duration d) {
  if (d.inHours > 0) return '${d.inHours} h ${d.inMinutes.remainder(60)} min';
  if (d.inMinutes > 0) {
    return '${d.inMinutes} min ${d.inSeconds.remainder(60)} s';
  }
  if (d.inSeconds > 0) {
    return '${(d.inMilliseconds / 1000).toStringAsFixed(1).replaceAll('.', ',')} s';
  }
  return '${d.inMilliseconds} ms';
}

String formatRelativeDate(DateTime date, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  final today = DateTime(ref.year, ref.month, ref.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;
  String two(int v) => v.toString().padLeft(2, '0');
  if (diff == 0) return 'Hoje, ${two(date.hour)}:${two(date.minute)}';
  if (diff == 1) return 'Ontem';
  if (diff < 7) return 'Há $diff dias';
  return '${two(date.day)}/${two(date.month)}/${date.year}';
}
