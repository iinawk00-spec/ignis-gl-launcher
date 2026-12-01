import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../pages/vehicle_settings_page.dart';

class VehicleWidget extends StatelessWidget {
  final AppThemeTokens tokens;
  const VehicleWidget({super.key, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.showVehicle) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: 'Open vehicle information',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VehicleSettingsPage())),
        child: Container(
          alignment: Alignment.bottomRight,
          padding: const EdgeInsets.all(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: tokens.glassFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.glassBorder.withOpacity(0.5)),
            ),
            child: Text(app.vehicleName, style: tokens.text(size: 11, color: tokens.secondaryText, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}
