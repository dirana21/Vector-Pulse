import 'package:flutter/material.dart';
import 'package:vector_pulse/domain/models/active_skill.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/core/services/save_system.dart'; 

class CharacterDef {
  final String name;
  final String role;
  final String passiveDesc;
  final String weaponName;
  final Color color;
  final IconData icon;
  final WeaponType startingWeapon;
  final ActiveSkillType activeSkill;

  final int price; 

  final double bonusHealth;
  final double bonusSpeed;
  final double bonusDamage;
  final double bonusMagnet;
  final double evasion;
  final int bonusExpMult;

  
  bool get isUnlocked => SaveSystem.unlockedCharacters.contains(name);

  Color get displayColor {
    final equippedSkin = heroSkinById(SaveSystem.equippedSkinForHero(name));
    return equippedSkin?.color ?? color;
  }

  const CharacterDef({
    required this.name,
    required this.role,
    required this.passiveDesc,
    required this.weaponName,
    required this.color,
    required this.icon,
    required this.startingWeapon,
    required this.activeSkill,
    this.price = 0,
    this.bonusHealth = 0,
    this.bonusSpeed = 0,
    this.bonusDamage = 0,
    this.bonusMagnet = 0,
    this.evasion = 0,
    this.bonusExpMult = 0,
  });
}

CharacterDef selectedGlobalCharacter = gameCharacters[0];

final List<CharacterDef> gameCharacters = [
  const CharacterDef(
    name: 'АВАНГАРД',
    role: 'Сбалансированный',
    passiveDesc: '+15% Скорость\n+50 Сбор лута',
    weaponName: 'Старт: Шрапнель',
    color: Colors.cyanAccent,
    icon: Icons.security,
    startingWeapon: WeaponType.shrapnel,
    activeSkill: ActiveSkillType.vanguardProtocol,
    price: 0,
    bonusSpeed: 60.0,
    bonusMagnet: 50.0,
  ),
  const CharacterDef(
    name: 'ФАНТОМ',
    role: 'Ассасин',
    passiveDesc: '+25% Уклонение\n-20 Макс Здоровье',
    weaponName: 'Старт: Глефа',
    color: Colors.purpleAccent,
    icon: Icons.visibility_off,
    startingWeapon: WeaponType.bladeSweep,
    activeSkill: ActiveSkillType.phantomShift,
    price: 500, 
    evasion: 0.25,
    bonusHealth: -20.0,
  ),
  const CharacterDef(
    name: 'ТЕХНОМАНТ',
    role: 'Призыватель',
    passiveDesc: 'Опыт x2 со старта\n+100 Сбор лута',
    weaponName: 'Старт: Дрон-Дроид',
    color: Colors.greenAccent,
    icon: Icons.memory,
    startingWeapon: WeaponType.droneSummon,
    activeSkill: ActiveSkillType.droneSwarm,
    price: 1500, 
    bonusExpMult: 1,
    bonusMagnet: 100.0,
  ),
  const CharacterDef(
    name: 'ТЕРАВАТТ',
    role: 'Стеклянная Пушка',
    passiveDesc: '+40% Урон\n-40 Макс Здоровье',
    weaponName: 'Старт: Молния',
    color: Colors.amberAccent,
    icon: Icons.electric_bolt,
    startingWeapon: WeaponType.lightning,
    activeSkill: ActiveSkillType.teslaCrown,
    price: 3000, 
    bonusDamage: 0.4,
    bonusHealth: -40.0,
  ),
  const CharacterDef(
    name: 'ГЕЛИОС',
    role: 'Штурмовик',
    passiveDesc: '+20% Урон\n+30 Скорость',
    weaponName: 'Старт: Огнемёт',
    color: Colors.deepOrangeAccent,
    icon: Icons.wb_sunny,
    startingWeapon: WeaponType.flamethrower,
    activeSkill: ActiveSkillType.solarFlare,
    price: 4500,
    bonusDamage: 0.2,
    bonusSpeed: 30.0,
  ),
  const CharacterDef(
    name: 'СИНГУЛЯР',
    role: 'Контроллер',
    passiveDesc: '+150 Сбор лута\n+20 Макс Здоровье',
    weaponName: 'Старт: Колодец',
    color: Color(0xFFB388FF),
    icon: Icons.blur_circular,
    startingWeapon: WeaponType.blackHole,
    activeSkill: ActiveSkillType.gravityLock,
    price: 6500,
    bonusMagnet: 150.0,
    bonusHealth: 20.0,
  ),
  const CharacterDef(
    name: 'РИКОШЕТ',
    role: 'Дуэлянт',
    passiveDesc: '+18% Уклонение\n+45 Скорость',
    weaponName: 'Старт: Диск',
    color: Colors.pinkAccent,
    icon: Icons.album,
    startingWeapon: WeaponType.bounceDisc,
    activeSkill: ActiveSkillType.discStorm,
    price: 8500,
    evasion: 0.18,
    bonusSpeed: 45.0,
  ),
  const CharacterDef(
    name: 'БАСТИОН',
    role: 'Танк',
    passiveDesc: '+60 Макс Здоровье\n-35 Скорость',
    weaponName: 'Старт: Аура',
    color: Color(0xFF69F0AE),
    icon: Icons.shield,
    startingWeapon: WeaponType.aura,
    activeSkill: ActiveSkillType.bastionWall,
    price: 11000,
    bonusHealth: 60.0,
    bonusSpeed: -35.0,
  ),
  const CharacterDef(
    name: 'ОРАКУЛ',
    role: 'Снайпер',
    passiveDesc: '+35% Урон\n-25 Макс Здоровье',
    weaponName: 'Старт: Лазер',
    color: Color(0xFF40C4FF),
    icon: Icons.remove_red_eye,
    startingWeapon: WeaponType.laser,
    activeSkill: ActiveSkillType.oracleMark,
    price: 14000,
    bonusDamage: 0.35,
    bonusHealth: -25.0,
  ),
  const CharacterDef(
    name: 'ВЕКТОР',
    role: 'Перехватчик',
    passiveDesc: '+35 Скорость\n+20% Урон',
    weaponName: 'Старт: Векторная пушка',
    color: Color(0xFF00E5FF),
    icon: Icons.navigation,
    startingWeapon: WeaponType.vectorCannon,
    activeSkill: ActiveSkillType.vectorBurst,
    price: 17500,
    bonusSpeed: 35.0,
    bonusDamage: 0.2,
  ),
  const CharacterDef(
    name: 'ОРБИТЕР',
    role: 'Навигатор',
    passiveDesc: '+50 Скорость\n+80 Сбор лута',
    weaponName: 'Старт: Орбита',
    color: Color(0xFF76FF03),
    icon: Icons.public,
    startingWeapon: WeaponType.orbital,
    activeSkill: ActiveSkillType.orbitalSurge,
    price: 21000,
    bonusSpeed: 50.0,
    bonusMagnet: 80.0,
  ),
  const CharacterDef(
    name: 'КВАЗАР',
    role: 'Плазмоид',
    passiveDesc: '+30% Урон\n-15 Макс Здоровье',
    weaponName: 'Старт: Плазма',
    color: Color(0xFFFFEA00),
    icon: Icons.flash_on,
    startingWeapon: WeaponType.plasma,
    activeSkill: ActiveSkillType.quasarVolley,
    price: 25000,
    bonusDamage: 0.3,
    bonusHealth: -15.0,
  ),
  const CharacterDef(
    name: 'САПЁР',
    role: 'Подрывник',
    passiveDesc: '+45 Макс Здоровье\n-15 Скорость',
    weaponName: 'Старт: Мины',
    color: Color(0xFFFF5252),
    icon: Icons.warning_amber,
    startingWeapon: WeaponType.mine,
    activeSkill: ActiveSkillType.minefield,
    price: 29500,
    bonusHealth: 45.0,
    bonusSpeed: -15.0,
  ),
  const CharacterDef(
    name: 'ХРОНОС',
    role: 'Ловкач',
    passiveDesc: '+20% Уклонение\n+30 Скорость',
    weaponName: 'Старт: Бумеранг',
    color: Color(0xFFB2FF59),
    icon: Icons.hourglass_top,
    startingWeapon: WeaponType.boomerang,
    activeSkill: ActiveSkillType.chronosField,
    price: 34500,
    evasion: 0.2,
    bonusSpeed: 30.0,
  ),
  const CharacterDef(
    name: 'АТЛАС',
    role: 'Разрушитель',
    passiveDesc: '+30 Макс Здоровье\n+20% Урон',
    weaponName: 'Старт: Метеор',
    color: Color(0xFFFF1744),
    icon: Icons.public_off,
    startingWeapon: WeaponType.meteor,
    activeSkill: ActiveSkillType.meteorCommand,
    price: 40000,
    bonusHealth: 30.0,
    bonusDamage: 0.2,
  ),
  const CharacterDef(
    name: 'ВАЛЬКИРИЯ',
    role: 'Канонир',
    passiveDesc: '+45% Урон\n-35 Макс Здоровье',
    weaponName: 'Старт: Рельсотрон',
    color: Color(0xFFB0BEC5),
    icon: Icons.linear_scale,
    startingWeapon: WeaponType.railgun,
    activeSkill: ActiveSkillType.valkyrieSalvo,
    price: 46000,
    bonusDamage: 0.45,
    bonusHealth: -35.0,
  ),
  const CharacterDef(
    name: 'ОБСИДИАН',
    role: 'Крепость',
    passiveDesc: '+70 Макс Здоровье\n-40 Скорость',
    weaponName: 'Старт: Шипы',
    color: Color(0xFFFFAB40),
    icon: Icons.landscape,
    startingWeapon: WeaponType.spikeTrail,
    activeSkill: ActiveSkillType.obsidianFortress,
    price: 53000,
    bonusHealth: 70.0,
    bonusSpeed: -40.0,
  ),
];
