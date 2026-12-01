class Formatters {
  Formatters._();

  static String bytes(int? bytes, {int decimals = 1}) {
    if (bytes == null || bytes <= 0) return '--';
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    double v = bytes.toDouble();
    int u = 0;
    while (v >= 1024 && u < units.length - 1) { v /= 1024; u++; }
    final d = u <= 1 ? 0 : decimals;
    return '${v.toStringAsFixed(d)} ${units[u]}';
  }

  static String durationMs(int ms) {
    if (ms < 0) ms = 0;
    final total = Duration(milliseconds: ms);
    final m = total.inMinutes;
    final s = total.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  static String pct(double? v) => v == null ? '--' : '${v.clamp(0, 100).toStringAsFixed(0)}%';
}
