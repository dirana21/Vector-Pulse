import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/data/synergies/synergy_registry.dart';
import 'package:vector_pulse/data/upgrades_db.dart';
import 'package:vector_pulse/domain/models/active_skill.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/domain/models/global_talent.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';
import 'package:vector_pulse/domain/models/hero_talent.dart';
import 'package:vector_pulse/domain/models/shop_item.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

void main() {
  test('english localization does not expose cyrillic gameplay text', () {
    SaveSystem.languageCode = 'en';
    final cyrillic = RegExp(r'[А-Яа-яЁё]');
    final values = <String>[
      for (final map in gameMaps) ...[
        map.name,
        map.subtitle,
        map.bossName,
      ],
      for (final character in gameCharacters) ...[
        character.name,
        character.role,
        character.passiveDesc,
        character.weaponName,
        activeSkillDatabase[character.activeSkill]!.name,
        activeSkillDatabase[character.activeSkill]!.description,
        for (final branch in heroTalentTree(character).branches) ...[
          branch.title,
          branch.subtitle,
          for (final node in branch.nodes) ...[
            node.title,
            node.description,
          ],
        ],
      ],
      for (final skin in heroSkins) ...[
        skin.name,
        skin.heroName,
        skin.subtitle,
      ],
      for (final weapon in weaponDatabase.values) weapon.name,
      for (final upgrade in allUpgradesDatabase) ...[
        upgrade.title,
        upgrade.description,
      ],
      for (final section in shopSectionStyles.values) section.title,
      for (final item in buildShopCatalog()) ...[
        item.title,
        item.subtitle,
        if (item.heroName != null) item.heroName!,
      ],
      for (final synergy in synergyRegistry) ...[
        synergy.name,
        synergy.description,
        synergy.combatRole,
        synergy.passiveName,
      ],
      for (final branch in globalTalentBranches) ...[
        branch.title,
        branch.description,
      ],
      for (final talent in globalTalentDatabase) ...[
        talent.title,
        talent.description,
      ],
      for (final archetype in BossArchetype.values)
        for (final healthRatio in <double>[0.9, 0.5, 0.1])
          (Boss(
            position: Offset.zero,
            archetype: archetype,
          )..health = 220000.0 * healthRatio).phaseName,
      'ФЕРРО-СЕТЬ: РЕЖЬ ЛИНИИ',
      'РАЗОРВИ КРУГ: DPS',
      'ВРЕМЯ СЛОМАНО: ПУЛИ НАЗАД',
      'ПЕТЛИ ВРЕМЕНИ',
      'НАЧЕРТИ ТРЕУГОЛЬНИК',
      'СВЕРХНОВАЯ: ИЩИ ТРЕУГОЛЬНИК',
      'КОД ЯДРА: 7 + 4 = ?',
      'СИНХРОНИЗАЦИЯ: 1, 3, 5, ?',
    ];

    final leaked = values
        .map(AppLocalizations.text)
        .where((value) => cyrillic.hasMatch(value))
        .toList();

    expect(leaked, isEmpty);
  });
}
