import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/active_skill.dart';
import 'package:vector_pulse/domain/models/character.dart';

part 'hero_talent_data.dart';

enum HeroTalentEffect {
  custom,
  skillPower,
  skillCooldown,
  skillDuration,
  skillRefund,
  skillApex,
  signatureDamage,
  signatureTempo,
  signatureReach,
  signatureTwin,
  signatureForm,
  mobility,
  harvest,
  phaseDrift,
  fieldPulse,
  vitality,
  repair,
  emergencyShield,
  bossWard,
  lastStand,
  sidearm,
  arsenalSync,
  bossBreaker,
  killRefresh,
  arsenalApex,
  combatInstinct,
}

class HeroTalentNode {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final HeroTalentEffect effect;

  const HeroTalentNode({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.effect,
  });
}

class HeroTalentBranch {
  final String id;
  final String title;
  final String subtitle;
  final Color color;
  final List<HeroTalentNode> nodes;

  const HeroTalentBranch({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.nodes,
  });
}

class HeroTalentTree {
  final ActiveSkillType heroKey;
  final List<HeroTalentBranch> branches;

  const HeroTalentTree({required this.heroKey, required this.branches});
}

class _TalentNodeSpec {
  final String title;
  final String description;

  const _TalentNodeSpec(this.title, this.description);
}

class _TalentBranchSpec {
  final String id;
  final String title;
  final String subtitle;
  final List<_TalentNodeSpec> nodes;

  const _TalentBranchSpec(this.id, this.title, this.subtitle, this.nodes);
}

String talentPrefixFor(ActiveSkillType type) => switch (type) {
  ActiveSkillType.vanguardProtocol => 'vanguard',
  ActiveSkillType.phantomShift => 'phantom',
  ActiveSkillType.droneSwarm => 'technomancer',
  ActiveSkillType.teslaCrown => 'terawatt',
  ActiveSkillType.solarFlare => 'helios',
  ActiveSkillType.gravityLock => 'singular',
  ActiveSkillType.discStorm => 'ricochet',
  ActiveSkillType.bastionWall => 'bastion',
  ActiveSkillType.oracleMark => 'oracle',
  ActiveSkillType.vectorBurst => 'vector',
  ActiveSkillType.orbitalSurge => 'orbiter',
  ActiveSkillType.quasarVolley => 'quasar',
  ActiveSkillType.minefield => 'sapper',
  ActiveSkillType.chronosField => 'chronos',
  ActiveSkillType.meteorCommand => 'atlas',
  ActiveSkillType.valkyrieSalvo => 'valkyrie',
  ActiveSkillType.obsidianFortress => 'obsidian',
};

HeroTalentTree heroTalentTree(CharacterDef character) {
  final prefix = talentPrefixFor(character.activeSkill);
  final specs = _talents[character.activeSkill]!;
  return HeroTalentTree(
    heroKey: character.activeSkill,
    branches: [
      for (final spec in specs)
        HeroTalentBranch(
          id: spec.id,
          title: spec.title,
          subtitle: spec.subtitle,
          color: _branchColor(spec.id, character.displayColor),
          nodes: [
            for (var i = 0; i < spec.nodes.length; i++)
              HeroTalentNode(
                id: '${prefix}_${spec.id}_${i + 1}',
                title: spec.nodes[i].title,
                description: spec.nodes[i].description,
                icon: _nodeIcon(spec.id, i + 1),
                effect: HeroTalentEffect.custom,
              ),
          ],
        ),
    ],
  );
}

Color _branchColor(String id, Color heroColor) => switch (id) {
  'skill' => heroColor,
  'weapon' => heroColor.withValues(alpha: 0.86),
  'style' => Colors.white70,
  'guard' => Colors.lightGreenAccent,
  'arsenal' => Colors.amberAccent,
  _ => heroColor,
};

IconData _nodeIcon(String branch, int tier) {
  if (tier == 5) return Icons.auto_awesome;
  return switch (branch) {
    'skill' => Icons.flare,
    'weapon' => Icons.crisis_alert,
    'style' => Icons.motion_photos_on,
    'guard' => Icons.health_and_safety,
    'arsenal' => Icons.hub,
    _ => Icons.radio_button_checked,
  };
}
