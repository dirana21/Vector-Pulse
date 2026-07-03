import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/features/gameplay/game_screen.dart';
import 'package:vector_pulse/features/base/achievements_screen.dart';
import 'package:vector_pulse/features/shop/shop_screen.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/domain/models/active_skill.dart';
import 'package:vector_pulse/core/assets/sprite_cache.dart';
import 'package:vector_pulse/core/services/save_system.dart'; 

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;
  late int _selectedMapId;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _selectedMapId = SaveSystem.selectedMapId;
    SpriteCache.loadHeroSkins().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  Future<void> _openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    setState(
      () {},
    ); 
  }

  GameMapDef get _selectedMap => gameMapById(_selectedMapId);

  Future<void> _toggleLanguage() async {
    await SaveSystem.setLanguage(SaveSystem.languageCode == 'ru' ? 'en' : 'ru');
    if (mounted) setState(() {});
  }

  Widget _buildMapSelector() {
    return SizedBox(
      height: 128,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: gameMaps.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final map = gameMaps[index];
          final unlocked = SaveSystem.unlockedMapIds.contains(map.id);
          final selected = map.id == _selectedMapId;
          return GestureDetector(
            onTap: unlocked
                ? () async {
                    setState(() => _selectedMapId = map.id);
                    await SaveSystem.saveSelectedMap(map.id);
                  }
                : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 230,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    map.backgroundColor,
                    selected
                        ? map.primaryColor.withValues(alpha: 0.24)
                        : Colors.black,
                  ],
                ),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: selected
                      ? map.primaryColor
                      : unlocked
                      ? map.primaryColor.withValues(alpha: 0.35)
                      : Colors.white12,
                  width: selected ? 2 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: map.primaryColor.withValues(alpha: 0.28),
                          blurRadius: 14,
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            unlocked ? map.icon : Icons.lock,
                            color: unlocked ? map.primaryColor : Colors.white30,
                            size: 23,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            context.lt(map.subtitle),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: unlocked
                                  ? map.primaryColor
                                  : Colors.white30,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.lt(map.name),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: unlocked ? Colors.white : Colors.white30,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        unlocked
                            ? context.trf('boss', {'name': context.lt(map.bossName)})
                            : context.trf('clear_sector', {'id': map.id - 1}),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: unlocked ? Colors.white54 : Colors.white24,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  if (selected)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Icon(
                        Icons.check_circle,
                        color: map.primaryColor,
                        size: 19,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuButton(String text, Color glowColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: glowColor.withValues(alpha: 0.8), width: 2),
          boxShadow: [
            BoxShadow(
              color: glowColor.withValues(alpha: 0.4),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 3.0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              final wave =
                  (math.sin(_bgController.value * math.pi * 2) + 1) * 0.5;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Transform.scale(
                    scale: 1.02 + wave * 0.025,
                    child: Image.asset(
                      'assets/menu/main_menu_pulse.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.24),
                          Colors.black.withValues(alpha: 0.04),
                          Colors.black.withValues(alpha: 0.44),
                          Colors.black.withValues(alpha: 0.82),
                        ],
                        stops: const [0.0, 0.26, 0.68, 1.0],
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.08),
                        radius: 1.15 + wave * 0.18,
                        colors: [
                          _selectedMap.primaryColor.withValues(alpha: 0.18),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  CustomPaint(
                    painter: _MainMenuPulsePainter(
                      progress: _bgController.value,
                      accent: _selectedMap.primaryColor,
                    ),
                  ),
                  child!,
                ],
              );
            },
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(0, 72, 0, 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Text(
                      'VECTOR\nPULSE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 60,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 8.0,
                        height: 1.1,
                        shadows: [
                          Shadow(color: Colors.cyanAccent, blurRadius: 20),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                    Column(
                      children: [
                        Icon(
                          selectedGlobalCharacter.icon,
                          color: selectedGlobalCharacter.displayColor,
                          size: 50,
                        ),
                        const SizedBox(height: 8),
                    Text(
                      context.trf('fighter', {
                        'name': context.lt(selectedGlobalCharacter.name),
                      }),
                          style: TextStyle(
                            color: selectedGlobalCharacter.displayColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.trf('skill', {
                        'name': context.lt(
                          activeSkillDatabase[selectedGlobalCharacter.activeSkill]!
                              .name,
                        ),
                      }),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.trf('mastery', {
                        'level': SaveSystem.masteryLevelForHero(
                          selectedGlobalCharacter.activeSkill.name,
                        ),
                        'max': SaveSystem.maxMasteryLevel,
                      }),
                      style: TextStyle(
                        color: selectedGlobalCharacter.displayColor.withValues(
                          alpha: 0.75,
                        ),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildMapSelector(),
                    const SizedBox(height: 18),
                    _buildMenuButton(
                      context.tr('start_run'),
                      _selectedMap.primaryColor,
                      () => _openScreen(
                        GameScreen(
                          character: selectedGlobalCharacter,
                          map: _selectedMap,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuButton(
                      context.tr('base'),
                      Colors.purpleAccent,
                      () => _openScreen(const AchievementsScreen()),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuButton(
                      context.tr('exit'),
                      Colors.redAccent,
                      SystemNavigator.pop,
                    ),
                  ],
                ),
              ),
            ),
          ),

          
          Positioned(
            top: 40,
            left: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.purpleAccent),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purpleAccent.withValues(alpha: 0.28),
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: IconButton(
                tooltip: context.tr('shop'),
                onPressed: () => _openScreen(const ShopScreen()),
                icon: const Icon(
                  Icons.storefront,
                  color: Colors.purpleAccent,
                  size: 26,
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 78,
            child: _LanguageButton(onTap: _toggleLanguage),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.monetization_on,
                    color: Colors.yellowAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${SaveSystem.globalGold}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 15),
                  const Icon(
                    Icons.diamond,
                    color: Colors.purpleAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${SaveSystem.globalCrystals}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final VoidCallback onTap;

  const _LanguageButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRu = SaveSystem.languageCode == 'ru';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.72)),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withValues(alpha: 0.18),
              blurRadius: 14,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, color: Colors.cyanAccent, size: 19),
            const SizedBox(width: 7),
            Text(
              isRu ? 'RU' : 'EN',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainMenuPulsePainter extends CustomPainter {
  final double progress;
  final Color accent;

  const _MainMenuPulsePainter({
    required this.progress,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.45);
    final wave = (math.sin(progress * math.pi * 2) + 1) * 0.5;
    final pulsePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 4; i++) {
      final t = (progress + i * 0.24) % 1.0;
      final radius = size.shortestSide * (0.14 + t * 0.42);
      pulsePaint
        ..color = accent.withValues(alpha: (1.0 - t) * 0.18)
        ..strokeWidth = 1.8 + (1.0 - t) * 2.4;
      canvas.drawCircle(center, radius, pulsePaint);
    }

    final beamPaint = Paint()
      ..color = accent.withValues(alpha: 0.08 + wave * 0.08)
      ..strokeWidth = 2.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawLine(
      Offset(center.dx, center.dy - size.height * 0.32),
      Offset(center.dx, center.dy + size.height * 0.28),
      beamPaint,
    );
    canvas.drawLine(
      Offset(center.dx - size.width * 0.36, center.dy),
      Offset(center.dx + size.width * 0.36, center.dy),
      beamPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MainMenuPulsePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accent != accent;
  }
}
