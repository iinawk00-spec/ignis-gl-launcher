import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';

class SpeedometerWidget extends StatelessWidget {
  final AppThemeTokens tokens;
  const SpeedometerWidget({super.key, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final speedKmh = app.activeSpeedKmh;
    final hasSource = app.speedSource == 'obd' ? app.vehicleState.obdConnected : (app.gpsPermissionGranted && app.gpsHasFix);
    final displaySpeed = (hasSource && speedKmh != null) ? (app.speedUnit == 'mph' ? speedKmh * 0.621371 : speedKmh) : null;
    final unit = app.speedUnit == 'mph' ? 'mph' : 'km/h';
    final status = !hasSource
        ? (app.speedSource == 'obd' ? (app.vehicleState.statusMessage ?? 'OBD not connected') : (!app.gpsPermissionGranted ? 'GPS permission needed' : 'Waiting for GPS fix'))
        : (app.speedSource == 'obd' ? 'OBD2' : 'GPS');

    return LayoutBuilder(builder: (context, c) {
      final size = math.min(c.maxWidth, c.maxHeight);
      return Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (app.speedAnalog)
                CustomPaint(size: Size.square(size), painter: _SpeedArcPainter(
                  progress: displaySpeed == null ? 0 : (displaySpeed / app.speedMaxScale).clamp(0.0, 1.0),
                  color: tokens.accent,
                  track: tokens.glassBorder.withOpacity(0.25),
                )),
              Padding(
                padding: EdgeInsets.all(size * 0.12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        displaySpeed == null ? '--' : displaySpeed.toStringAsFixed(0),
                        style: tokens.text(size: size * 0.28, weight: FontWeight.w700, height: 1.0),
                        maxLines: 1,
                      ),
                    ),
                    SizedBox(height: size * 0.01),
                    Text(unit, style: tokens.text(size: size * 0.07, color: tokens.secondaryText, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                    SizedBox(height: size * 0.04),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          app.speedSource == 'obd' ? Icons.directions_car : Icons.gps_fixed,
                          size: size * 0.055,
                          color: hasSource ? tokens.accent : tokens.secondaryText,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            status,
                            style: tokens.text(size: size * 0.045, color: hasSource ? tokens.secondaryText : Colors.orangeAccent, weight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: size * 0.02),
                    Text('Max ${app.speedMaxScale}', style: tokens.text(size: size * 0.038, color: tokens.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _SpeedArcPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color track;
  _SpeedArcPainter({required this.progress, required this.color, required this.track});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    const start = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;
    final bg = Paint()..style=PaintingStyle.stroke..strokeWidth=8..strokeCap=StrokeCap.round..color=track;
    final fg = Paint()..style=PaintingStyle.stroke..strokeWidth=8..strokeCap=StrokeCap.round..color=color;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweepTotal, false, bg);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweepTotal * progress, false, fg);
  }

  @override
  bool shouldRepaint(covariant _SpeedArcPainter old) => old.progress != progress || old.color != color || old.track != track;
}
