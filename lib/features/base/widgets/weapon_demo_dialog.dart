import 'package:flutter/material.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/features/base/widgets/weapon_combat_preview.dart';

class WeaponPreviewDialog extends StatelessWidget {
  final WeaponType weaponType;
  final Color glowColor;

  const WeaponPreviewDialog({
    super.key,
    required this.weaponType,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        height: 400,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: glowColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: glowColor.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: glowColor.withValues(alpha: 0.2),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
              ),
              child: Center(
                child: Text(
                  context.tr('combat_simulation_short'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            Expanded(
              child: WeaponCombatPreview(
                weaponType: weaponType,
                borderRadius: BorderRadius.zero,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  context.tr('close'),
                  style: TextStyle(
                    color: glowColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
