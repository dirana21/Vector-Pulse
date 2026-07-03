import 'package:flutter/material.dart';

import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/hero_talent.dart';

class TalentTreeDialog extends StatefulWidget {
  final CharacterDef character;

  const TalentTreeDialog({super.key, required this.character});

  @override
  State<TalentTreeDialog> createState() => _TalentTreeDialogState();
}

class _TalentTreeDialogState extends State<TalentTreeDialog> {
  String _selectedBranchId = 'skill';
  String _selectedNodeId = 'skill_power';

  String get _heroKey => widget.character.activeSkill.name;

  HeroTalentBranch _selectedBranch(HeroTalentTree tree) {
    return tree.branches.firstWhere(
      (branch) => branch.id == _selectedBranchId,
      orElse: () => tree.branches.first,
    );
  }

  int _selectedNodeIndex(HeroTalentBranch branch) {
    final index = branch.nodes.indexWhere((node) => node.id == _selectedNodeId);
    return index < 0 ? 0 : index;
  }

  Future<void> _buyNode(HeroTalentBranch branch, int nodeIndex) async {
    final node = branch.nodes[nodeIndex];
    final prerequisite = nodeIndex == 0 ? null : branch.nodes[nodeIndex - 1].id;
    final success = await SaveSystem.purchaseHeroTalent(
      _heroKey,
      node.id,
      prerequisite: prerequisite,
    );
    if (!mounted) return;
    setState(() {});
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('talent_need_previous_or_point'),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _resetBranch(HeroTalentBranch branch) async {
    final changed = await SaveSystem.resetHeroTalentBranch(
      _heroKey,
      branch.nodes.map((node) => node.id),
    );
    if (!mounted) return;
    setState(() {});
    if (changed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('branch_reset_done')),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Widget _buildTalentNode(HeroTalentBranch branch, int index) {
    final node = branch.nodes[index];
    final purchased = SaveSystem.hasHeroTalent(_heroKey, node.id);
    final prerequisiteMet =
        index == 0 ||
        SaveSystem.hasHeroTalent(_heroKey, branch.nodes[index - 1].id);
    final selected =
        branch.id == _selectedBranchId && node.id == _selectedNodeId;
    final canBuy =
        !purchased &&
        prerequisiteMet &&
        SaveSystem.availableTalentPoints(_heroKey) > 0;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            _selectedBranchId = branch.id;
            _selectedNodeId = node.id;
          });
        },
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: selected ? 64 : 56,
              height: selected ? 64 : 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: purchased
                      ? [
                          Colors.white,
                          branch.color,
                          branch.color.withValues(alpha: 0.28),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.1),
                          branch.color.withValues(alpha: canBuy ? 0.28 : 0.08),
                          const Color(0xFF080A12),
                        ],
                ),
                border: Border.all(
                  color: selected
                      ? Colors.white
                      : purchased || canBuy
                      ? branch.color
                      : Colors.white24,
                  width: selected ? 3 : 2,
                ),
                boxShadow: selected || canBuy
                    ? [
                        BoxShadow(
                          color: branch.color.withValues(
                            alpha: selected ? 0.55 : 0.28,
                          ),
                          blurRadius: selected ? 20 : 12,
                          spreadRadius: selected ? 2 : 0,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                purchased
                    ? Icons.check_rounded
                    : prerequisiteMet
                    ? node.icon
                    : Icons.lock_rounded,
                color: purchased || canBuy || selected
                    ? Colors.white
                    : Colors.white30,
                size: selected ? 30 : 25,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              context.lt(node.title),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected || purchased ? Colors.white : Colors.white54,
                fontSize: 9,
                height: 1.08,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranch(HeroTalentBranch branch) {
    final unlockedCount = branch.nodes
        .where((node) => SaveSystem.hasHeroTalent(_heroKey, node.id))
        .length;
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            branch.color.withValues(alpha: 0.11),
            Colors.white.withValues(alpha: 0.018),
          ],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: branch.color.withValues(alpha: 0.38)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.lt(branch.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: branch.color,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      context.lt(branch.subtitle),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$unlockedCount/${branch.nodes.length}',
                style: TextStyle(
                  color: branch.color,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 92,
            child: Stack(
              children: [
                Positioned(
                  left: 48,
                  right: 48,
                  top: 27,
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          branch.color.withValues(alpha: 0.75),
                          branch.color.withValues(alpha: 0.18),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < branch.nodes.length; i++)
                      _buildTalentNode(branch, i),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedTalent(HeroTalentBranch branch, int nodeIndex) {
    final node = branch.nodes[nodeIndex];
    final purchased = SaveSystem.hasHeroTalent(_heroKey, node.id);
    final prerequisiteMet =
        nodeIndex == 0 ||
        SaveSystem.hasHeroTalent(_heroKey, branch.nodes[nodeIndex - 1].id);
    final points = SaveSystem.availableTalentPoints(_heroKey);
    final canBuy = !purchased && prerequisiteMet && points > 0;
    final branchHasTalents = branch.nodes.any(
      (talent) => SaveSystem.hasHeroTalent(_heroKey, talent.id),
    );
    final status = purchased
        ? context.tr('talent_active')
        : !prerequisiteMet
        ? context.tr('need_previous_node')
        : points <= 0
        ? context.tr('no_free_points')
        : context.tr('ready_to_unlock');
    final buyButton = FilledButton.icon(
      onPressed: canBuy ? () => _buyNode(branch, nodeIndex) : null,
      style: FilledButton.styleFrom(
        backgroundColor: branch.color,
        foregroundColor: Colors.black,
        disabledBackgroundColor: Colors.white12,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      icon: Icon(purchased ? Icons.check : Icons.add, size: 15),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          purchased ? context.tr('opened') : context.tr('spend_one'),
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0E18),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: branch.color, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: branch.color.withValues(alpha: 0.16),
            blurRadius: 18,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: branch.color.withValues(alpha: 0.16),
              border: Border.all(color: branch.color, width: 2),
            ),
            child: Icon(node.icon, color: branch.color, size: 29),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.lt(node.title),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  context.lt(node.description),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 9),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final statusText = Text(
                      status,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: purchased
                            ? Colors.greenAccent
                            : canBuy
                            ? Colors.amberAccent
                            : Colors.white38,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    );
                    if (constraints.maxWidth < 270) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          statusText,
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 150),
                              child: buyButton,
                            ),
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: statusText),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 0,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 150),
                            child: buyButton,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (branchHasTalents) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => _resetBranch(branch),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.restart_alt, size: 15),
                      label: Text(
                        context.tr('reset_branch'),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tree = heroTalentTree(widget.character);
    final branch = _selectedBranch(tree);
    final nodeIndex = _selectedNodeIndex(branch);
    final xp = SaveSystem.masteryXpForHero(_heroKey);
    final level = SaveSystem.masteryLevelForHero(_heroKey);
    final points = SaveSystem.availableTalentPoints(_heroKey);
    final isMax = level >= SaveSystem.maxMasteryLevel;
    final currentThreshold =
        SaveSystem.masteryLevelThresholds[(level - 1)
            .clamp(0, SaveSystem.masteryLevelThresholds.length - 1)
            .toInt()];
    final nextThreshold = isMax
        ? currentThreshold
        : SaveSystem.masteryLevelThresholds[level];
    final progress = isMax
        ? 1.0
        : ((xp - currentThreshold) / (nextThreshold - currentThreshold))
              .clamp(0.0, 1.0)
              .toDouble();

    return Dialog(
      insetPadding: const EdgeInsets.all(10),
      backgroundColor: const Color(0xFF05070D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: widget.character.displayColor, width: 2),
      ),
      child: SafeArea(
        child: SizedBox(
          width: 620,
          height: MediaQuery.sizeOf(context).height * 0.92,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 13, 7, 8),
                child: Row(
                  children: [
                    Icon(
                      widget.character.icon,
                      color: widget.character.displayColor,
                      size: 29,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${context.tr('matrix')}: ${context.lt(widget.character.name)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: widget.character.displayColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '${context.trf('level_short', {'level': '$level/${SaveSystem.maxMasteryLevel}'})}  ·  ${context.trf('free_points', {'value': points})}',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        color: widget.character.displayColor,
                        backgroundColor: Colors.white12,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      isMax ? '$xp XP' : '$xp / $nextThreshold XP',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _buildSelectedTalent(branch, nodeIndex),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  itemCount: tree.branches.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _buildBranch(tree.branches[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
