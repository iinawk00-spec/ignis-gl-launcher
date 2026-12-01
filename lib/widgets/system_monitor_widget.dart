import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';

class SystemMonitorWidget extends StatelessWidget {
  final AppThemeTokens tokens;
  const SystemMonitorWidget({super.key, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = app.telemetryState;
    final items = <_Metric>[];
    if (app.showCpu) items.add(_Metric('CPU', Formatters.pct(t.cpuPercent), Icons.memory));
    if (app.showRam) items.add(_Metric('RAM', t.ramPercent == null ? '--' : '${Formatters.pct(t.ramPercent)}\n${Formatters.bytes(t.ramUsedBytes)} / ${Formatters.bytes(t.ramTotalBytes)}', Icons.speed));
    if (app.showStorage) items.add(_Metric('Storage', t.storagePercent == null ? '--' : '${Formatters.pct(t.storagePercent)}\n${Formatters.bytes(t.storageUsedBytes)} / ${Formatters.bytes(t.storageTotalBytes)}', Icons.storage));
    if (app.showOutsideTemp) items.add(_Metric('Outside', app.formatTemp(t.outsideTempC), Icons.thermostat));
    if (app.showHeadUnitTemp) items.add(_Metric('HU Temp', app.formatTemp(t.headUnitTempC), Icons.developer_board));
    if (app.showCpuTemp) items.add(_Metric('CPU Temp', app.formatTemp(t.cpuTempC), Icons.whatshot));
    // Keep bar stable: show up to 5 slots; if more selected, prioritize first 5.
    final shown = items.take(5).toList();
    if (shown.isEmpty) {
      return Center(child: Text('No monitor metrics enabled', style: tokens.text(size: 13, color: tokens.secondaryText)));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          for (int i = 0; i < shown.length; i++) ...[
            Expanded(child: _MetricCell(metric: shown[i], tokens: tokens)),
            if (i != shown.length - 1) Container(width: 1, margin: const EdgeInsets.symmetric(vertical: 8), color: tokens.glassBorder.withOpacity(0.35)),
          ],
        ],
      ),
    );
  }
}

class _Metric {
  final String label;
  final String value;
  final IconData icon;
  const _Metric(this.label, this.value, this.icon);
}

class _MetricCell extends StatelessWidget {
  final _Metric metric;
  final AppThemeTokens tokens;
  const _MetricCell({required this.metric, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(metric.icon, size: 18, color: tokens.accent),
          const SizedBox(height: 4),
          Text(metric.label, style: tokens.text(size: 11, color: tokens.secondaryText, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(metric.value, textAlign: TextAlign.center, style: tokens.text(size: 12, weight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
