import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/boss.dart';

class GameMapDef {
  final int id;
  final String name;
  final String subtitle;
  final String description;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final IconData icon;
  final BossArchetype bossArchetype;
  final String bossName;
  final List<String> bossIntroLines;
  final double bossHealthMultiplier;
  final double experienceMultiplier;
  final int musicTheme;

  const GameMapDef({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.icon,
    required this.bossArchetype,
    required this.bossName,
    this.bossIntroLines = const [],
    required this.bossHealthMultiplier,
    required this.experienceMultiplier,
    required this.musicTheme,
  });
}

const gameMaps = [
  GameMapDef(
    id: 1,
    name: 'НЕОНОВАЯ МАТРИЦА',
    subtitle: 'КИБЕР-СЕТЬ',
    description:
        'Строгая координатная сетка пульсирует в такт музыке и режет пространство световыми осями.',
    primaryColor: Color(0xFF00E5FF),
    secondaryColor: Color(0xFFFF2BD6),
    backgroundColor: Color(0xFF020711),
    icon: Icons.grid_4x4,
    bossArchetype: BossArchetype.tesseract,
    bossName: 'ТЕССЕРАКТ',
    bossIntroLines: [
      'Гиперкуб разворачивает измерения.',
      'Оси X и Y становятся лезвиями.',
      'Тессеракт входит в плоскость.',
    ],
    bossHealthMultiplier: 1.00,
    experienceMultiplier: 1.0,
    musicTheme: 0,
  ),
  GameMapDef(
    id: 2,
    name: 'КВАНТОВЫЙ РЕАКТОР',
    subtitle: 'КОЛЛАЙДЕР',
    description:
        'Огромный круглый реактор, где магнитные поля сворачивают снаряды и свет в спирали.',
    primaryColor: Color(0xFFFFEA00),
    secondaryColor: Color(0xFF80D8FF),
    backgroundColor: Color(0xFF070A11),
    icon: Icons.radio_button_checked,
    bossArchetype: BossArchetype.pulsar,
    bossName: 'ПУЛЬСАР',
    bossIntroLines: [
      'Ядро сжимается до невозможной плотности.',
      'Спирали Архимеда сходятся на арене.',
      'Пульсар начинает отсчет сверхновой.',
    ],
    bossHealthMultiplier: 1.18,
    experienceMultiplier: 1.0,
    musicTheme: 1,
  ),
  GameMapDef(
    id: 3,
    name: 'МАГНИТНЫЕ ПУСТОШИ',
    subtitle: 'РЖАВОЕ ПОЛЕ',
    description:
        'Ржавое поле с металлической стружкой, где каждый импульс собирает рой в новую форму.',
    primaryColor: Color(0xFFFF6D00),
    secondaryColor: Color(0xFF9E9E9E),
    backgroundColor: Color(0xFF120907),
    icon: Icons.scatter_plot,
    bossArchetype: BossArchetype.ferroSwarm,
    bossName: 'ФЕРРО-РОЙ',
    bossIntroLines: [
      'Стружка поднимается с земли.',
      'Пять сотен граней ищут общий центр.',
      'Ферро-Рой становится жидким металлом.',
    ],
    bossHealthMultiplier: 1.36,
    experienceMultiplier: 1.0,
    musicTheme: 2,
  ),
  GameMapDef(
    id: 4,
    name: 'ФРАКТАЛЬНАЯ БЕЗДНА',
    subtitle: 'МАНДЕЛЬБРОТ',
    description:
        'Пространство без краев медленно закручивается во фрактал и прячет мины в петлях.',
    primaryColor: Color(0xFFB388FF),
    secondaryColor: Color(0xFFFF4081),
    backgroundColor: Color(0xFF080315),
    icon: Icons.all_inclusive,
    bossArchetype: BossArchetype.ouroboros,
    bossName: 'УРОБОРОС',
    bossIntroLines: [
      'Кривая замыкает саму себя.',
      'Петли бездны рождают новые ловушки.',
      'Уроборос рисует конец забега.',
    ],
    bossHealthMultiplier: 1.54,
    experienceMultiplier: 1.0,
    musicTheme: 3,
  ),
  GameMapDef(
    id: 5,
    name: 'СТЕКЛЯННЫЙ ЛАБИРИНТ',
    subtitle: 'ЗЕРКАЛА',
    description:
        'Края экрана работают как зеркала, а каждый луч возвращается под новым углом.',
    primaryColor: Color(0xFFE1F5FE),
    secondaryColor: Color(0xFF00B0FF),
    backgroundColor: Color(0xFF030A12),
    icon: Icons.diamond,
    bossArchetype: BossArchetype.prism,
    bossName: 'ПРИЗМА',
    bossIntroLines: [
      'Стекло запоминает траектории.',
      'Отражения становятся телами.',
      'Призма выбирает настоящий угол.',
    ],
    bossHealthMultiplier: 1.72,
    experienceMultiplier: 1.0,
    musicTheme: 4,
  ),
  GameMapDef(
    id: 6,
    name: 'КАМЕРА ХРОНОСА',
    subtitle: 'ИЗМЕРЕНИЕ ВРЕМЕНИ',
    description:
        'Гигантские циферблаты и шестеренки крутятся в разные стороны и ломают темп боя.',
    primaryColor: Color(0xFFFFD54F),
    secondaryColor: Color(0xFFBCAAA4),
    backgroundColor: Color(0xFF100D08),
    icon: Icons.schedule,
    bossArchetype: BossArchetype.astrolabe,
    bossName: 'АСТРОЛЯБИЯ',
    bossIntroLines: [
      'Внешнее кольцо идет по часовой.',
      'Внутреннее кольцо идет против.',
      'Астролябия заводит бой заново.',
    ],
    bossHealthMultiplier: 1.90,
    experienceMultiplier: 1.0,
    musicTheme: 5,
  ),
  GameMapDef(
    id: 7,
    name: 'АКУСТИЧЕСКАЯ ПУСТОТА',
    subtitle: 'ВОЛНОВАЯ ДОРОЖКА',
    description:
        'Эквалайзеры прыгают по краям, а безопасные зоны рождаются в узлах звуковой волны.',
    primaryColor: Color(0xFF76FF03),
    secondaryColor: Color(0xFFFFF176),
    backgroundColor: Color(0xFF050D05),
    icon: Icons.graphic_eq,
    bossArchetype: BossArchetype.resonance,
    bossName: 'РЕЗОНАНС',
    bossIntroLines: [
      'Бас собирает круги на земле.',
      'Пустота начинает звучать.',
      'Резонанс закрывает проход к центру.',
    ],
    bossHealthMultiplier: 2.08,
    experienceMultiplier: 1.0,
    musicTheme: 6,
  ),
  GameMapDef(
    id: 8,
    name: 'МОРЕ ДАННЫХ',
    subtitle: 'БИНАРНЫЙ ШУМ',
    description:
        'Зеленый код и клеточные автоматы рождают стены, QR-поля и процедурные коридоры.',
    primaryColor: Color(0xFF00E676),
    secondaryColor: Color(0xFF69F0AE),
    backgroundColor: Color(0xFF010B04),
    icon: Icons.qr_code_2,
    bossArchetype: BossArchetype.algorithm,
    bossName: 'АЛГОРИТМ',
    bossIntroLines: [
      'Паттерн-планер пересекает поле.',
      'Черные клетки ждут своей очереди.',
      'Алгоритм строит лабиринт вокруг цели.',
    ],
    bossHealthMultiplier: 2.26,
    experienceMultiplier: 1.0,
    musicTheme: 7,
  ),
  GameMapDef(
    id: 9,
    name: 'АБСОЛЮТНЫЙ НУЛЬ',
    subtitle: 'ШЕСТИУГОЛЬНАЯ СЕТКА',
    description:
        'Замороженная арена с идеальной гекс-сеткой и фрактальной снежной бурей.',
    primaryColor: Color(0xFFB3E5FC),
    secondaryColor: Color(0xFF40C4FF),
    backgroundColor: Color(0xFF031018),
    icon: Icons.ac_unit,
    bossArchetype: BossArchetype.kochFractal,
    bossName: 'ФРАКТАЛ КОХА',
    bossIntroLines: [
      'Треугольник обрастает новыми гранями.',
      'Ледяная геометрия становится пилой.',
      'Фрактал Коха рассыпается в бурю.',
    ],
    bossHealthMultiplier: 2.44,
    experienceMultiplier: 1.0,
    musicTheme: 8,
  ),
  GameMapDef(
    id: 10,
    name: 'АПЕКС',
    subtitle: 'КРАЙ ВСЕЛЕННОЙ',
    description:
        'Абсолютная черная пустота, где белый свет стирает участки экрана и оставляет только геометрию.',
    primaryColor: Color(0xFFFFD740),
    secondaryColor: Colors.white,
    backgroundColor: Colors.black,
    icon: Icons.change_history,
    bossArchetype: BossArchetype.primeArchitect,
    bossName: 'ПРАЙМ-АРХИТЕКТОР',
    bossIntroLines: [
      'Фон исчезает.',
      'Золотые кольца сходятся вокруг глаза.',
      'Прайм-Архитектор стирает лишнее.',
    ],
    bossHealthMultiplier: 2.70,
    experienceMultiplier: 1.0,
    musicTheme: 9,
  ),
];

GameMapDef gameMapById(int id) =>
    gameMaps.firstWhere((map) => map.id == id, orElse: () => gameMaps.first);
