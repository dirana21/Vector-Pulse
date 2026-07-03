import 'package:flutter/material.dart';

import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/data/synergies/synergy_registry.dart';
import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/features/base/widgets/weapon_combat_preview.dart';

class WeaponTab extends StatefulWidget {
  const WeaponTab({super.key});

  @override
  State<WeaponTab> createState() => _WeaponTabState();
}

class _WeaponTabState extends State<WeaponTab> {
  late final List<WeaponInfo> baseWeapons;
  late final List<WeaponInfo> evolutionWeapons;
  late WeaponInfo previewWeapon;
  bool showEvolutions = false;

  @override
  void initState() {
    super.initState();
    baseWeapons = weaponDatabase.values
        .where((weapon) => !synergyByEvolvedWeapon.containsKey(weapon.type))
        .toList();
    evolutionWeapons = synergyRegistry
        .map((synergy) => synergy.evolvedInfo)
        .toList();
    previewWeapon = baseWeapons.first;
  }

  void _selectCategory(bool evolutions) {
    setState(() {
      showEvolutions = evolutions;
      previewWeapon = (evolutions ? evolutionWeapons : baseWeapons).first;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 600 ? 6 : 4;
    final weapons = showEvolutions ? evolutionWeapons : baseWeapons;
    final synergy = synergyByEvolvedWeapon[previewWeapon.type];

    return Column(
      children: [
        _CategorySelector(
          showEvolutions: showEvolutions,
          onChanged: _selectCategory,
        ),
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          height: 220,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: previewWeapon.color.withValues(
                alpha: synergy == null ? 0.55 : 0.95,
              ),
              width: synergy == null ? 2 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: previewWeapon.color.withValues(
                  alpha: synergy == null ? 0.18 : 0.55,
                ),
                blurRadius: synergy == null ? 25 : 38,
                spreadRadius: synergy == null ? 3 : 7,
              ),
            ],
          ),
          child: WeaponCombatPreview(
            key: ValueKey(previewWeapon.type),
            weaponType: previewWeapon.type,
          ),
        ),
        const SizedBox(height: 15),
        _WeaponInfoPanel(weapon: previewWeapon, synergy: synergy),
        const SizedBox(height: 15),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.0,
            ),
            itemCount: weapons.length,
            itemBuilder: (context, index) {
              final weapon = weapons[index];
              final isSelected = previewWeapon.type == weapon.type;
              final evolution = synergyByEvolvedWeapon[weapon.type];
              return GestureDetector(
                onTap: () => setState(() => previewWeapon = weapon),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    gradient: evolution == null
                        ? null
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              evolution.color.withValues(
                                alpha: isSelected ? 0.45 : 0.20,
                              ),
                              Colors.black,
                              evolution.color.withValues(alpha: 0.12),
                            ],
                          ),
                    color: evolution == null
                        ? (isSelected
                              ? weapon.color.withValues(alpha: 0.3)
                              : Colors.black)
                        : null,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: isSelected
                          ? weapon.color
                          : evolution == null
                          ? Colors.white24
                          : evolution.color.withValues(alpha: 0.55),
                      width: isSelected ? 2.5 : 1,
                    ),
                    boxShadow: evolution != null && isSelected
                        ? [
                            BoxShadow(
                              color: evolution.color.withValues(alpha: 0.55),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              weapon.icon,
                              color: weapon.color,
                              size: evolution == null ? 28 : 31,
                              shadows: evolution == null
                                  ? null
                                  : [
                                      Shadow(
                                        color: evolution.color,
                                        blurRadius: 12,
                                      ),
                                    ],
                            ),
                            const SizedBox(height: 5),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Text(
                                  context.lt(weapon.name),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: evolution == null
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (evolution != null)
                        const Positioned(
                          top: 5,
                          right: 6,
                          child: Icon(
                            Icons.auto_awesome,
                            color: Colors.amberAccent,
                            size: 14,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final bool showEvolutions;
  final ValueChanged<bool> onChanged;

  const _CategorySelector({
    required this.showEvolutions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Widget button({
      required String text,
      required IconData icon,
      required bool selected,
      required VoidCallback onTap,
    }) {
      final color = selected
          ? (showEvolutions ? Colors.amberAccent : Colors.cyanAccent)
          : Colors.white38;
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.14) : Colors.black,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color, width: selected ? 2 : 1),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.25),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 7),
                Text(
                  text,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(
          text: context.tr('weapon'),
          icon: Icons.security,
          selected: !showEvolutions,
          onTap: () => onChanged(false),
        ),
        const SizedBox(width: 10),
        button(
          text: context.tr('evolutions'),
          icon: Icons.auto_awesome,
          selected: showEvolutions,
          onTap: () => onChanged(true),
        ),
      ],
    );
  }
}

class _WeaponInfoPanel extends StatelessWidget {
  final WeaponInfo weapon;
  final SynergyDefinition? synergy;

  const _WeaponInfoPanel({required this.weapon, required this.synergy});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
      decoration: BoxDecoration(
        gradient: synergy == null
            ? null
            : LinearGradient(
                colors: [
                  synergy!.color.withValues(alpha: 0.20),
                  Colors.white.withValues(alpha: 0.04),
                  synergy!.color.withValues(alpha: 0.08),
                ],
              ),
        color: synergy == null ? Colors.white.withValues(alpha: 0.05) : null,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: synergy == null
              ? Colors.white12
              : synergy!.color.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (synergy != null) ...[
                const Icon(
                  Icons.auto_awesome,
                  color: Colors.amberAccent,
                  size: 19,
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    context.lt(weapon.name).toUpperCase(),
                    style: TextStyle(
                      color: weapon.color,
                      fontSize: synergy == null ? 24 : 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.5,
                      shadows: synergy == null
                          ? null
                          : [Shadow(color: synergy!.color, blurRadius: 12)],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          if (synergy == null)
            Column(
              children: [
                Text(
                  context.tr('combat_simulation'),
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                Text(
                  context.tr('weapon_upgrade_rule'),
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            )
          else ...[
            Text(
              context.lt(synergy!.description),
              style: const TextStyle(color: Colors.white70, fontSize: 11),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  synergy!.baseInfo.icon,
                  color: synergy!.baseInfo.color,
                  size: 17,
                ),
                const SizedBox(width: 5),
                Text(
                  '${context.lt(synergy!.baseInfo.name)} · ${context.trf('level_short', {'level': 10})}',
                  style: TextStyle(
                    color: synergy!.baseInfo.color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('+', style: TextStyle(color: Colors.white54)),
                ),
                Icon(
                  synergy!.passiveIcon,
                  color: synergy!.passiveColor,
                  size: 17,
                ),
                const SizedBox(width: 5),
                Text(
                  context.lt(synergy!.passiveName),
                  style: TextStyle(
                    color: synergy!.passiveColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              context.tr('requirement_evolution'),
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              context.lt(synergy!.combatRole).toUpperCase(),
              style: TextStyle(
                color: synergy!.color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
