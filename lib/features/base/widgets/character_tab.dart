import 'package:flutter/material.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/active_skill.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/features/base/widgets/menu_painters.dart';
import 'package:vector_pulse/features/base/widgets/talent_tree_dialog.dart';
import 'package:vector_pulse/features/base/widgets/weapon_demo_dialog.dart';

class CharacterTab extends StatefulWidget {
  final double menuTime;
  const CharacterTab({super.key, required this.menuTime});

  @override
  State<CharacterTab> createState() => _CharacterTabState();
}

class _CharacterTabState extends State<CharacterTab> {
  CharacterDef previewChar = selectedGlobalCharacter;
  String? _busySkinId;

  void _buyCharacter() async {
    bool success = await SaveSystem.buyCharacter(
      previewChar.name,
      previewChar.price,
    );
    if (success) {
      setState(() {});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('not_enough_gold').toUpperCase()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _activateCharacter() async {
    setState(() => selectedGlobalCharacter = previewChar);
    await SaveSystem.saveSelectedCharacter(previewChar.name);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${context.lt(previewChar.name)} READY!'),
        backgroundColor: previewChar.displayColor,
      ),
    );
  }

  Future<void> _buyOrEquipSkin(HeroSkinDef skin) async {
    if (_busySkinId != null ||
        SaveSystem.isSkinEquipped(skin.heroName, skin.id)) {
      return;
    }

    if (!previewChar.isUnlocked) {
      _showSkinMessage(context.tr('hero_locked_first'), false);
      return;
    }

    final alreadyOwned = SaveSystem.ownsSkin(skin.id);
    if (!alreadyOwned && SaveSystem.globalCrystals < skin.priceCrystals) {
      _showSkinMessage(context.tr('not_enough_diamonds'), false);
      return;
    }

    setState(() => _busySkinId = skin.id);
    final success = await SaveSystem.buySkin(
      skin.heroName,
      skin.id,
      skin.priceCrystals,
    );

    if (!mounted) return;
    setState(() => _busySkinId = null);
    _showSkinMessage(
      success
          ? alreadyOwned
                ? '${context.lt(skin.name)} ${context.tr('equipped').toLowerCase()}.'
                : '${context.lt(skin.name)} ${context.tr('bought').toLowerCase()}.'
          : context.tr('skin_apply_failed'),
      success,
    );
  }

  Future<void> _equipDefaultSkin() async {
    final busyId = 'default:${previewChar.name}';
    if (_busySkinId != null || SaveSystem.isDefaultSkinEquipped(previewChar.name)) {
      return;
    }

    if (!previewChar.isUnlocked) {
      _showSkinMessage(context.tr('hero_locked_first'), false);
      return;
    }

    setState(() => _busySkinId = busyId);
    final success = await SaveSystem.unequipSkin(previewChar.name);

    if (!mounted) return;
    setState(() => _busySkinId = null);
    _showSkinMessage(
      success ? context.tr('default_skin_equipped') : context.tr('default_skin_already'),
      success,
    );
  }

  void _showSkinMessage(String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success
            ? Colors.greenAccent.shade700
            : Colors.redAccent,
      ),
    );
  }

  Widget _buildSkinShelf(Color previewColor) {
    final skins = heroSkinsForHero(previewChar.name);
    if (skins.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.auto_awesome, color: previewColor, size: 18),
            const SizedBox(width: 8),
            Text(
              context.tr('hero_skins'),
              style: TextStyle(
                color: previewColor,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.purpleAccent),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.diamond,
                    color: Colors.purpleAccent,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${SaveSystem.globalCrystals}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 178,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: skins.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) return _buildDefaultSkinCard();
              return _buildSkinCard(skins[index - 1]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultSkinCard() {
    final skinColor = previewChar.color;
    final equipped = SaveSystem.isDefaultSkinEquipped(previewChar.name);
    final busyId = 'default:${previewChar.name}';
    final busy = _busySkinId == busyId;
    final canTap = previewChar.isUnlocked && !equipped && !busy;
    final label = busy
        ? '...'
        : !previewChar.isUnlocked
        ? context.tr('hero_locked')
        : equipped
        ? context.tr('equipped')
        : context.tr('equip');
    final actionIcon = equipped ? Icons.check_circle : Icons.checkroom;

    return Container(
      width: 188,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: equipped
              ? skinColor
              : skinColor.withValues(alpha: previewChar.isUnlocked ? 0.5 : 0.24),
          width: equipped ? 2 : 1,
        ),
        boxShadow: [
          if (equipped)
            BoxShadow(
              color: skinColor.withValues(alpha: 0.22),
              blurRadius: 18,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: skinColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: skinColor.withValues(alpha: 0.22)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    painter: GridBackgroundPainter(skinColor),
                    size: const Size(double.infinity, double.infinity),
                  ),
                  CustomPaint(
                    painter: MenuHeroPainter(
                      char: previewChar,
                      time: widget.menuTime,
                      overrideColor: skinColor,
                      spriteSize: 74,
                      showEquippedSkin: false,
                    ),
                    size: const Size(62, 62),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(previewChar.icon, color: skinColor, size: 18),
                  ),
                  if (!previewChar.isUnlocked)
                    Container(
                      color: Colors.black.withValues(alpha: 0.55),
                      child: const Center(
                        child: Icon(
                          Icons.lock_outline,
                          color: Colors.redAccent,
                          size: 28,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('default_skin'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: skinColor,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            context.tr('default_skin_desc'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 32,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                side: BorderSide(
                  color: canTap || equipped
                      ? skinColor
                      : Colors.white.withValues(alpha: 0.18),
                ),
                backgroundColor: equipped
                    ? skinColor.withValues(alpha: 0.18)
                    : Colors.black.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: canTap ? _equipDefaultSkin : null,
              icon: Icon(actionIcon, size: 15),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkinCard(HeroSkinDef skin) {
    final owned = SaveSystem.ownsSkin(skin.id);
    final equipped = SaveSystem.isSkinEquipped(skin.heroName, skin.id);
    final busy = _busySkinId == skin.id;
    final canAfford = SaveSystem.globalCrystals >= skin.priceCrystals;
    final canTap =
        previewChar.isUnlocked && !equipped && !busy && (owned || canAfford);
    final label = busy
        ? '...'
        : !previewChar.isUnlocked
        ? context.tr('hero_locked')
        : equipped
        ? context.tr('equipped')
        : owned
        ? context.tr('equip')
        : '${skin.priceCrystals} ${context.tr('diamonds').toUpperCase()}';
    final actionIcon = equipped
        ? Icons.check_circle
        : owned
        ? Icons.checkroom
        : Icons.diamond;

    return Container(
      width: 188,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: equipped
              ? skin.color
              : skin.color.withValues(alpha: owned ? 0.55 : 0.28),
          width: equipped ? 2 : 1,
        ),
        boxShadow: [
          if (equipped)
            BoxShadow(
              color: skin.color.withValues(alpha: 0.25),
              blurRadius: 18,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: skin.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: skin.color.withValues(alpha: 0.22)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    painter: GridBackgroundPainter(skin.color),
                    size: const Size(double.infinity, double.infinity),
                  ),
                  CustomPaint(
                    painter: MenuHeroPainter(
                      char: previewChar,
                      time: widget.menuTime,
                      overrideColor: skin.color,
                      previewSkin: skin,
                      spriteSize: 74,
                    ),
                    size: const Size(62, 62),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(skin.icon, color: skin.color, size: 18),
                  ),
                  if (!previewChar.isUnlocked)
                    Container(
                      color: Colors.black.withValues(alpha: 0.55),
                      child: const Center(
                        child: Icon(
                          Icons.lock_outline,
                          color: Colors.redAccent,
                          size: 28,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.lt(skin.name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: skin.color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            context.lt(skin.subtitle),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 32,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                side: BorderSide(
                  color: canTap || equipped
                      ? skin.color
                      : Colors.white.withValues(alpha: 0.18),
                ),
                backgroundColor: equipped
                    ? skin.color.withValues(alpha: 0.18)
                    : Colors.black.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: canTap ? () => _buyOrEquipSkin(skin) : null,
              icon: Icon(actionIcon, size: 15),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewColor = previewChar.displayColor;
    return Column(
      children: [
        
        Container(
          height: 220,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: previewColor.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: previewColor.withValues(alpha: 0.15),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                painter: GridBackgroundPainter(previewColor),
                size: const Size(double.infinity, double.infinity),
              ),
              CustomPaint(
                painter: MenuHeroPainter(
                  char: previewChar,
                  time: widget.menuTime,
                ),
                size: const Size(100, 100),
              ),
              if (!previewChar.isUnlocked)
                Container(
                  color: Colors.black.withValues(alpha: 0.7),
                  child: const Center(
                    child: Icon(
                      Icons.lock_outline,
                      color: Color(0xCCFF5252),
                      size: 100,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 15),

        
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12),
            ),
            
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          context.lt(previewChar.name),
                          style: TextStyle(
                            color: previewColor,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        context.lt(previewChar.role),
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    color: Colors.white24,
                    height: 20,
                    thickness: 2,
                  ),
                  Text(
                    context.lt(previewChar.passiveDesc),
                    style: const TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 20), 

                  GestureDetector(
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => WeaponPreviewDialog(
                        weaponType: previewChar.startingWeapon,
                        glowColor: previewColor,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: previewColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_circle_fill, color: previewColor),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              '${context.tr('weapon')}: ${context.lt(previewChar.weaponName)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20), 

                  Builder(
                    builder: (context) {
                      final skill =
                          activeSkillDatabase[previewChar.activeSkill]!;
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: skill.color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: skill.color.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(skill.icon, color: skill.color, size: 25),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${context.tr('active_skill')}: ${context.lt(skill.name)}',
                                    style: TextStyle(
                                      color: skill.color,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${context.lt(skill.description)} ${context.trf('cooldown_seconds', {'value': skill.cooldown.toInt()})}',
                                    style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 11,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  if (previewChar.isUnlocked) ...[
                    Builder(
                      builder: (context) {
                        final heroKey = previewChar.activeSkill.name;
                        final masteryLevel = SaveSystem.masteryLevelForHero(
                          heroKey,
                        );
                        final freePoints = SaveSystem.availableTalentPoints(
                          heroKey,
                        );
                        return SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: previewColor, width: 2),
                              backgroundColor: previewColor.withValues(
                                alpha: 0.08,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            onPressed: () async {
                              await showDialog<void>(
                                context: context,
                                builder: (_) =>
                                    TalentTreeDialog(character: previewChar),
                              );
                              if (mounted) setState(() {});
                            },
                            icon: Icon(Icons.account_tree, color: previewColor),
                            label: Text(
                              '${context.tr('talents')} · ${context.trf('mastery', {'level': masteryLevel, 'max': SaveSystem.maxMasteryLevel})}'
                              '${freePoints > 0 ? ' · ${context.trf('points_short', {'value': freePoints})}' : ''}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: previewColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  _buildSkinShelf(previewColor),
                  if (heroSkinsForHero(previewChar.name).isNotEmpty)
                    const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: previewChar.isUnlocked
                        ? ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  selectedGlobalCharacter.name ==
                                      previewChar.name
                                  ? previewColor.withValues(alpha: 0.3)
                                  : Colors.transparent,
                              side: BorderSide(color: previewColor, width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onPressed: _activateCharacter,
                            child: Text(
                              selectedGlobalCharacter.name == previewChar.name
                                  ? context.tr('active')
                                  : context.tr('activate'),
                              style: TextStyle(
                                color: previewColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          )
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amberAccent.withValues(
                                alpha: 0.1,
                              ),
                              side: const BorderSide(
                                color: Colors.amberAccent,
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onPressed: _buyCharacter,
                            child: Text(
                              '${context.tr('buy')} (${previewChar.price} 🪙)',
                              style: const TextStyle(
                                color: Colors.amberAccent,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),

        
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: gameCharacters.length,
            itemBuilder: (context, index) {
              final char = gameCharacters[index];
              final charColor = char.displayColor;
              bool isSelected = previewChar.name == char.name;
              return GestureDetector(
                onTap: () => setState(() => previewChar = char),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 90,
                  margin: const EdgeInsets.only(right: 15),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? charColor.withValues(alpha: 0.2)
                        : Colors.black,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: char.isUnlocked
                          ? (isSelected ? charColor : Colors.white24)
                          : Colors.redAccent.withValues(alpha: 0.5),
                      width: isSelected ? 3 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: charColor.withValues(alpha: 0.5),
                              blurRadius: 10,
                            ),
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        char.isUnlocked ? char.icon : Icons.lock,
                        color: char.isUnlocked ? charColor : Colors.redAccent,
                        size: 35,
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          char.isUnlocked
                              ? context.lt(char.name)
                              : context.tr('secret'),
                          style: TextStyle(
                            color: char.isUnlocked
                                ? Colors.white
                                : Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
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
