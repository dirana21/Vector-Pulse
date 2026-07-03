import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/domain/models/global_talent.dart';

const double _treeNodeSize = 62;
const double _treeNodeWidgetWidth = 96;

class GlobalTalentTab extends StatefulWidget {
  const GlobalTalentTab({super.key});

  @override
  State<GlobalTalentTab> createState() => _GlobalTalentTabState();
}

class _GlobalTalentTabState extends State<GlobalTalentTab> {
  String? _busyTalentId;
  String _selectedTalentId = globalTalentDatabase.first.id;

  Future<void> _buy(GlobalTalentDef talent) async {
    if (_busyTalentId != null || !SaveSystem.canPurchaseGlobalTalent(talent)) {
      return;
    }
    setState(() => _busyTalentId = talent.id);
    final success = await SaveSystem.purchaseGlobalTalent(talent);
    if (!mounted) return;
    setState(() => _busyTalentId = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '${context.lt(talent.title)}: ${context.trf('level_short', {'level': SaveSystem.globalTalentLevel(talent.id)})}'
              : context.tr('talent_locked_or_gold'),
        ),
        backgroundColor: success ? Colors.green : Colors.redAccent,
      ),
    );
  }

  void _select(GlobalTalentDef talent) {
    setState(() => _selectedTalentId = talent.id);
  }

  Future<void> _openTalentPopover(
    GlobalTalentDef talent,
    Offset anchor,
  ) async {
    _select(talent);
    var popoverBusy = false;

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            final media = MediaQuery.of(dialogContext);
            final panelWidth = math.max(
              232.0,
              math.min(312.0, media.size.width - 24),
            );
            const estimatedHeight = 246.0;
            final maxLeft = math.max(12.0, media.size.width - panelWidth - 12);
            final left = math.max(
              12.0,
              math.min(maxLeft, anchor.dx - panelWidth / 2),
            );
            final bottomLimit =
                media.size.height -
                estimatedHeight -
                media.padding.bottom -
                10;
            var top = anchor.dy + 14;
            if (top > bottomLimit) {
              top = anchor.dy - estimatedHeight - 14;
            }
            top = math.max(
              media.padding.top + 8,
              math.min(bottomLimit, top),
            );

            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );

            return Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => Navigator.of(dialogContext).pop(),
                  ),
                ),
                Positioned(
                  left: left,
                  top: top,
                  width: panelWidth,
                  child: FadeTransition(
                    opacity: curved,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
                      alignment: Alignment.topCenter,
                      child: Material(
                        color: Colors.transparent,
                        child: _GlobalTalentDetailPanel(
                          talent: talent,
                          busy: popoverBusy || _busyTalentId == talent.id,
                          compact: true,
                          onBuy: () async {
                            if (popoverBusy) return;
                            setDialogState(() => popoverBusy = true);
                            await _buy(talent);
                            if (dialogContext.mounted) {
                              setDialogState(() => popoverBusy = false);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final branches = [
      for (final branch in globalTalentBranches)
        _GlobalTalentBranchTree(
          branch: branch,
          selectedTalentId: _selectedTalentId,
          onSelect: (talent, anchor) {
            _openTalentPopover(talent, anchor);
          },
        ),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GlobalTalentHeader(),
          const SizedBox(height: 16),
          for (var i = 0; i < branches.length; i++) ...[
            branches[i],
            if (i != branches.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _GlobalTalentHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.cyanAccent.withValues(alpha: 0.12),
            Colors.purpleAccent.withValues(alpha: 0.07),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.36)),
        boxShadow: [
          BoxShadow(
            color: Colors.cyanAccent.withValues(alpha: 0.08),
            blurRadius: 18,
          ),
        ],
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 590),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.tr('global_talent_tree'),
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppLocalizations.tr('global_talent_hint'),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ResourceChip(
                icon: Icons.monetization_on,
                color: Colors.yellowAccent,
                text: '${SaveSystem.globalGold}',
              ),
              _ResourceChip(
                icon: Icons.account_tree,
                color: Colors.greenAccent,
                text: '${SaveSystem.globalTalentTotalLevel}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlobalTalentBranchTree extends StatelessWidget {
  final GlobalTalentBranchDef branch;
  final String selectedTalentId;
  final void Function(GlobalTalentDef talent, Offset anchor) onSelect;

  const _GlobalTalentBranchTree({
    required this.branch,
    required this.selectedTalentId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final talents = globalTalentsForBranch(branch.id);
    final unlockedCount = talents
        .where((talent) => SaveSystem.globalTalentLevel(talent.id) > 0)
        .length;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: branch.color.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: branch.color.withValues(alpha: 0.06),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: branch.color.withValues(alpha: 0.13),
                  border: Border.all(color: branch.color.withValues(alpha: 0.7)),
                ),
                child: Icon(branch.icon, color: branch.color, size: 23),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.lt(branch.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.lt(branch.description),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _BranchCounter(
                color: branch.color,
                text: '$unlockedCount/${talents.length}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 310,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _GlobalTreePainter(
                          talents: talents,
                          totalLevel: SaveSystem.globalTalentTotalLevel,
                        ),
                      ),
                    ),
                    for (final talent in talents)
                      Positioned(
                        left:
                            _treeCenterX(constraints.maxWidth, talent) -
                            _treeNodeWidgetWidth / 2,
                        top:
                            _treeCenterY(constraints.maxHeight, talent) -
                            _treeNodeSize / 2,
                        width: _treeNodeWidgetWidth,
                        child: _TalentCircleNode(
                          talent: talent,
                          selected: talent.id == selectedTalentId,
                          onTap: (anchor) => onSelect(talent, anchor),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GlobalTreePainter extends CustomPainter {
  final List<GlobalTalentDef> talents;
  final int totalLevel;

  const _GlobalTreePainter({
    required this.talents,
    required this.totalLevel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final byId = {for (final talent in talents) talent.id: talent};
    for (final talent in talents) {
      final prerequisiteId = talent.prerequisiteId;
      if (prerequisiteId == null) continue;
      final parent = byId[prerequisiteId];
      if (parent == null) continue;

      final start = Offset(_treeCenterX(size.width, parent), _treeCenterY(size.height, parent));
      final end = Offset(_treeCenterX(size.width, talent), _treeCenterY(size.height, talent));
      final midY = (start.dy + end.dy) / 2;
      final active = SaveSystem.globalTalentLevel(parent.id) > 0;
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(start.dx, midY, end.dx, midY, end.dx, end.dy);

      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.42)
          ..strokeWidth = 8
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      if (active) {
        canvas.drawPath(
          path,
          Paint()
            ..color = talent.color.withValues(alpha: 0.22)
            ..strokeWidth = 10
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = active
              ? talent.color.withValues(alpha: 0.82)
              : Colors.white.withValues(alpha: 0.16)
          ..strokeWidth = active ? 4 : 2.6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlobalTreePainter oldDelegate) =>
      oldDelegate.talents != talents || oldDelegate.totalLevel != totalLevel;
}

class _TalentCircleNode extends StatefulWidget {
  final GlobalTalentDef talent;
  final bool selected;
  final ValueChanged<Offset> onTap;

  const _TalentCircleNode({
    required this.talent,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_TalentCircleNode> createState() => _TalentCircleNodeState();
}

class _TalentCircleNodeState extends State<_TalentCircleNode> {
  Offset? _lastTapPosition;

  @override
  Widget build(BuildContext context) {
    final talent = widget.talent;
    final selected = widget.selected;
    final level = SaveSystem.globalTalentLevel(talent.id);
    final unlocked = SaveSystem.isGlobalTalentUnlocked(talent);
    final maxed = SaveSystem.isGlobalTalentMaxed(talent);
    final canBuy = SaveSystem.canPurchaseGlobalTalent(talent);
    final muted = !unlocked;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) => _lastTapPosition = details.globalPosition,
      onTap: () {
        final box = context.findRenderObject() as RenderBox?;
        final fallback = box == null
            ? Offset.zero
            : box.localToGlobal(box.size.center(Offset.zero));
        widget.onTap(_lastTapPosition ?? fallback);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 170),
                width: selected ? 70 : _treeNodeSize,
                height: selected ? 70 : _treeNodeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: muted
                        ? [
                            Colors.white.withValues(alpha: 0.08),
                            Colors.white.withValues(alpha: 0.03),
                            const Color(0xFF070913),
                          ]
                        : [
                            Colors.white.withValues(alpha: maxed ? 0.9 : 0.34),
                            talent.color.withValues(alpha: maxed ? 0.88 : 0.34),
                            talent.color.withValues(alpha: canBuy ? 0.16 : 0.07),
                          ],
                  ),
                  border: Border.all(
                    color: selected
                        ? Colors.white
                        : maxed
                        ? Colors.white
                        : unlocked
                        ? talent.color.withValues(alpha: canBuy ? 0.95 : 0.52)
                        : Colors.white24,
                    width: selected ? 3 : 2,
                  ),
                  boxShadow: muted
                      ? null
                      : [
                          BoxShadow(
                            color: talent.color.withValues(
                              alpha: selected ? 0.48 : 0.22,
                            ),
                            blurRadius: selected ? 22 : 12,
                            spreadRadius: selected ? 2 : 0,
                          ),
                        ],
                ),
                child: Icon(
                  unlocked
                      ? maxed
                          ? Icons.check_rounded
                          : talent.icon
                      : Icons.lock_rounded,
                  color: muted ? Colors.white38 : Colors.white,
                  size: selected ? 31 : 26,
                ),
              ),
              Positioned(
                right: 4,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.84),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: muted ? Colors.white24 : talent.color,
                    ),
                  ),
                  child: Text(
                    '$level/${talent.maxLevel}',
                    style: TextStyle(
                      color: muted ? Colors.white38 : talent.color,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.lt(talent.title),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : muted
                  ? Colors.white38
                  : Colors.white70,
              fontSize: 9,
              height: 1.05,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlobalTalentDetailPanel extends StatelessWidget {
  final GlobalTalentDef talent;
  final bool busy;
  final bool modal;
  final bool compact;
  final VoidCallback? onClose;
  final Future<void> Function() onBuy;

  const _GlobalTalentDetailPanel({
    required this.talent,
    required this.busy,
    this.modal = false,
    this.compact = false,
    this.onClose,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final level = SaveSystem.globalTalentLevel(talent.id);
    final maxed = SaveSystem.isGlobalTalentMaxed(talent);
    final unlocked = SaveSystem.isGlobalTalentUnlocked(talent);
    final canBuy = SaveSystem.canPurchaseGlobalTalent(talent);
    final cost = SaveSystem.globalTalentGoldCost(talent);
    final prerequisite = talent.prerequisiteId == null
        ? null
        : globalTalentById(talent.prerequisiteId!);
    final status = maxed
          ? context.tr('node_maxed')
        : unlocked
        ? context.tr('next_level_available')
        : context.trf('requires_node', {
            'name': context.lt(prerequisite?.title ?? ''),
          });
    final iconSize = compact ? 42.0 : 58.0;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      child: Container(
        key: ValueKey(talent.id),
        padding: EdgeInsets.all(compact ? 11 : 15),
        decoration: BoxDecoration(
          color: const Color(0xFF090C16),
          borderRadius: BorderRadius.circular(compact ? 11 : 14),
          border: Border.all(color: talent.color.withValues(alpha: 0.58)),
          boxShadow: [
            BoxShadow(
              color: talent.color.withValues(alpha: compact ? 0.18 : 0.10),
              blurRadius: compact ? 18 : 24,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: talent.color.withValues(alpha: 0.14),
                    border: Border.all(color: talent.color, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: talent.color.withValues(alpha: 0.22),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Icon(
                    talent.icon,
                    color: talent.color,
                    size: compact ? 23 : 30,
                  ),
                ),
                SizedBox(width: compact ? 9 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.lt(talent.title),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 13 : 16,
                          fontWeight: FontWeight.w900,
                          height: 1.08,
                        ),
                      ),
                      SizedBox(height: compact ? 3 : 5),
                      Text(
                        status,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: maxed
                              ? Colors.greenAccent
                              : unlocked
                              ? talent.color
                              : Colors.white38,
                          fontSize: compact ? 9.5 : 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (modal) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: onClose,
                    tooltip: context.tr('close'),
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ],
            ),
            SizedBox(height: compact ? 9 : 13),
            Text(
              context.lt(talent.description),
              maxLines: compact ? 3 : null,
              overflow: compact ? TextOverflow.ellipsis : null,
              style: TextStyle(
                color: Colors.white70,
                fontSize: compact ? 11 : 12,
                height: compact ? 1.18 : 1.28,
              ),
            ),
            SizedBox(height: compact ? 9 : 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (level / talent.maxLevel).clamp(0.0, 1.0).toDouble(),
                minHeight: compact ? 5 : 8,
                color: talent.color,
                backgroundColor: Colors.white.withValues(alpha: 0.11),
              ),
            ),
            SizedBox(height: compact ? 8 : 12),
            Wrap(
              spacing: compact ? 6 : 8,
              runSpacing: compact ? 6 : 8,
              children: [
                _DetailPill(
                  icon: Icons.layers,
                  color: talent.color,
                  label: context.tr('level'),
                  value: '$level/${talent.maxLevel}',
                  compact: compact,
                ),
                _DetailPill(
                  icon: Icons.trending_up,
                  color: Colors.greenAccent,
                  label: context.tr('current'),
                  value: talent.valueText(level),
                  compact: compact,
                ),
                _DetailPill(
                  icon: Icons.add_circle,
                  color: Colors.amberAccent,
                  label: context.tr('next'),
                  value: maxed ? context.tr('max') : talent.valueText(level + 1),
                  compact: compact,
                ),
                _DetailPill(
                  icon: Icons.monetization_on,
                  color: Colors.yellowAccent,
                  label: context.tr('price'),
                  value: maxed ? context.tr('done') : '$cost',
                  compact: compact,
                ),
              ],
            ),
            SizedBox(height: compact ? 10 : 14),
            FilledButton.icon(
              onPressed: canBuy && !busy ? () => onBuy() : null,
              style: FilledButton.styleFrom(
                backgroundColor: talent.color,
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
                disabledForegroundColor: Colors.white38,
                padding: EdgeInsets.symmetric(vertical: compact ? 9 : 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(compact ? 8 : 10),
                ),
              ),
              icon: busy
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      maxed
                          ? Icons.check
                          : unlocked
                          ? Icons.add
                          : Icons.lock,
                    ),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  maxed
                      ? context.tr('maximum')
                      : unlocked
                      ? context.trf('buy_for_gold', {'cost': cost})
                      : context.tr('locked'),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final bool compact;

  const _DetailPill({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: compact ? 82 : 118),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(compact ? 8 : 10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: compact ? 14 : 16),
          SizedBox(width: compact ? 5 : 7),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: compact ? 8 : 9,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 10 : 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BranchCounter extends StatelessWidget {
  final Color color;
  final String text;

  const _BranchCounter({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.36)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ResourceChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _ResourceChip({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.44),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.46)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

double _treeCenterX(double width, GlobalTalentDef talent) {
  final usable = math.max(0.0, width - _treeNodeSize - 16);
  return _treeNodeSize / 2 + 8 + usable * talent.treeX;
}

double _treeCenterY(double height, GlobalTalentDef talent) {
  final usable = math.max(0.0, height - _treeNodeSize - 12);
  return _treeNodeSize / 2 + 6 + usable * talent.treeY;
}
