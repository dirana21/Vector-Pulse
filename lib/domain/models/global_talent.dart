import 'package:flutter/material.dart';

enum GlobalTalentStat {
  damage,
  experience,
  magnet,
  powerUps,
  enemyDensity,
  gold,
}

class GlobalTalentBranchDef {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const GlobalTalentBranchDef({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class GlobalTalentDef {
  final String id;
  final String branchId;
  final int tier;
  final String? prerequisiteId;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final GlobalTalentStat stat;
  final int maxLevel;
  final int baseGoldCost;
  final int goldCostStep;
  final double valuePerLevel;
  final String valueSuffix;
  final double treeX;
  final double treeY;

  const GlobalTalentDef({
    required this.id,
    required this.branchId,
    required this.tier,
    this.prerequisiteId,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.stat,
    required this.maxLevel,
    required this.baseGoldCost,
    required this.goldCostStep,
    required this.valuePerLevel,
    this.valueSuffix = '%',
    required this.treeX,
    required this.treeY,
  });

  int goldCostForLevel(int currentLevel) =>
      baseGoldCost + goldCostStep * currentLevel;

  String valueText(int level) {
    final value = valuePerLevel * level;
    if (valueSuffix == 'px') return '+${value.toStringAsFixed(0)}';
    return '+${value.toStringAsFixed(0)}$valueSuffix';
  }
}

const globalTalentBranches = <GlobalTalentBranchDef>[
  GlobalTalentBranchDef(
    id: 'combat',
    title: 'ВЕТКА БОЯ',
    description: 'Постоянный урон и больше врагов для быстрого фарма.',
    icon: Icons.local_fire_department,
    color: Colors.redAccent,
  ),
  GlobalTalentBranchDef(
    id: 'growth',
    title: 'ВЕТКА РОСТА',
    description: 'Больше опыта и золота с каждого забега.',
    icon: Icons.auto_graph,
    color: Colors.blueAccent,
  ),
  GlobalTalentBranchDef(
    id: 'field',
    title: 'ВЕТКА ПОЛЯ',
    description: 'Шире сбор наград и чаще временные усиления.',
    icon: Icons.radar,
    color: Colors.cyanAccent,
  ),
];

const globalTalentDatabase = <GlobalTalentDef>[
  GlobalTalentDef(
    id: 'damage_protocol',
    branchId: 'combat',
    tier: 0,
    title: 'Боевой Протокол',
    description: 'Постоянно увеличивает урон всего оружия и активных навыков.',
    icon: Icons.local_fire_department,
    color: Colors.redAccent,
    stat: GlobalTalentStat.damage,
    maxLevel: 10,
    baseGoldCost: 450,
    goldCostStep: 210,
    valuePerLevel: 4,
    treeX: 0.50,
    treeY: 0.08,
  ),
  GlobalTalentDef(
    id: 'piercing_vector',
    branchId: 'combat',
    tier: 1,
    prerequisiteId: 'damage_protocol',
    title: 'Пробивной Вектор',
    description: 'Добавляет еще больше общего урона после первого боевого узла.',
    icon: Icons.bolt,
    color: Colors.deepOrangeAccent,
    stat: GlobalTalentStat.damage,
    maxLevel: 8,
    baseGoldCost: 760,
    goldCostStep: 260,
    valuePerLevel: 3,
    treeX: 0.23,
    treeY: 0.35,
  ),
  GlobalTalentDef(
    id: 'hunt_density',
    branchId: 'combat',
    tier: 1,
    prerequisiteId: 'damage_protocol',
    title: 'Плотность Охоты',
    description: 'На арене появляется больше врагов, значит больше опыта и золота.',
    icon: Icons.groups_3,
    color: Colors.greenAccent,
    stat: GlobalTalentStat.enemyDensity,
    maxLevel: 8,
    baseGoldCost: 680,
    goldCostStep: 260,
    valuePerLevel: 4,
    treeX: 0.77,
    treeY: 0.35,
  ),
  GlobalTalentDef(
    id: 'overload_ammunition',
    branchId: 'combat',
    tier: 2,
    prerequisiteId: 'piercing_vector',
    title: 'Перегруз Боезапаса',
    description: 'Сильно усиливает урон для поздних волн и боев с боссами.',
    icon: Icons.rocket_launch,
    color: Colors.orangeAccent,
    stat: GlobalTalentStat.damage,
    maxLevel: 6,
    baseGoldCost: 1080,
    goldCostStep: 340,
    valuePerLevel: 5,
    treeX: 0.30,
    treeY: 0.66,
  ),
  GlobalTalentDef(
    id: 'war_beacon',
    branchId: 'combat',
    tier: 2,
    prerequisiteId: 'hunt_density',
    title: 'Боевой Маяк',
    description: 'Враги появляются чаще, чтобы сильная сборка быстрее фармила ресурсы.',
    icon: Icons.cell_tower,
    color: Colors.greenAccent,
    stat: GlobalTalentStat.enemyDensity,
    maxLevel: 6,
    baseGoldCost: 1120,
    goldCostStep: 360,
    valuePerLevel: 5,
    treeX: 0.70,
    treeY: 0.66,
  ),
  GlobalTalentDef(
    id: 'apex_protocol',
    branchId: 'combat',
    tier: 3,
    prerequisiteId: 'overload_ammunition',
    title: 'Апекс-Протокол',
    description: 'Финальный боевой узел: большой постоянный бонус ко всему урону.',
    icon: Icons.whatshot,
    color: Colors.redAccent,
    stat: GlobalTalentStat.damage,
    maxLevel: 5,
    baseGoldCost: 1550,
    goldCostStep: 480,
    valuePerLevel: 6,
    treeX: 0.50,
    treeY: 0.92,
  ),
  GlobalTalentDef(
    id: 'xp_matrix',
    branchId: 'growth',
    tier: 0,
    title: 'Матрица Опыта',
    description: 'Дает больше опыта и ускоряет прокачку героя в забеге.',
    icon: Icons.auto_graph,
    color: Colors.blueAccent,
    stat: GlobalTalentStat.experience,
    maxLevel: 10,
    baseGoldCost: 380,
    goldCostStep: 190,
    valuePerLevel: 5,
    treeX: 0.50,
    treeY: 0.08,
  ),
  GlobalTalentDef(
    id: 'gold_extractor',
    branchId: 'growth',
    tier: 1,
    prerequisiteId: 'xp_matrix',
    title: 'Экстрактор Золота',
    description: 'Чаще дает золото с врагов и повышает ценность выпадений.',
    icon: Icons.monetization_on,
    color: Colors.yellowAccent,
    stat: GlobalTalentStat.gold,
    maxLevel: 10,
    baseGoldCost: 590,
    goldCostStep: 240,
    valuePerLevel: 6,
    treeX: 0.24,
    treeY: 0.35,
  ),
  GlobalTalentDef(
    id: 'memory_lattice',
    branchId: 'growth',
    tier: 1,
    prerequisiteId: 'xp_matrix',
    title: 'Решетка Памяти',
    description: 'Дополнительно ускоряет набор опыта на любой локации.',
    icon: Icons.psychology_alt,
    color: Colors.lightBlueAccent,
    stat: GlobalTalentStat.experience,
    maxLevel: 8,
    baseGoldCost: 650,
    goldCostStep: 230,
    valuePerLevel: 4,
    treeX: 0.76,
    treeY: 0.35,
  ),
  GlobalTalentDef(
    id: 'jackpot_seed',
    branchId: 'growth',
    tier: 2,
    prerequisiteId: 'gold_extractor',
    title: 'Зерно Джекпота',
    description: 'Золотые выпадения становятся заметно ценнее в долгом забеге.',
    icon: Icons.savings,
    color: Colors.amberAccent,
    stat: GlobalTalentStat.gold,
    maxLevel: 6,
    baseGoldCost: 1080,
    goldCostStep: 330,
    valuePerLevel: 8,
    treeX: 0.26,
    treeY: 0.66,
  ),
  GlobalTalentDef(
    id: 'training_loop',
    branchId: 'growth',
    tier: 2,
    prerequisiteId: 'memory_lattice',
    title: 'Петля Тренировки',
    description: 'Дает еще больше опыта, если уже вложены очки в ветку роста.',
    icon: Icons.all_inclusive,
    color: Colors.blueAccent,
    stat: GlobalTalentStat.experience,
    maxLevel: 6,
    baseGoldCost: 1040,
    goldCostStep: 330,
    valuePerLevel: 6,
    treeX: 0.74,
    treeY: 0.66,
  ),
  GlobalTalentDef(
    id: 'prosperity_core',
    branchId: 'growth',
    tier: 3,
    prerequisiteId: 'jackpot_seed',
    title: 'Ядро Достатка',
    description: 'Финальный узел фарма: каждый забег приносит больше золота.',
    icon: Icons.workspace_premium,
    color: Colors.yellowAccent,
    stat: GlobalTalentStat.gold,
    maxLevel: 4,
    baseGoldCost: 1600,
    goldCostStep: 520,
    valuePerLevel: 10,
    treeX: 0.50,
    treeY: 0.92,
  ),
  GlobalTalentDef(
    id: 'magnet_field',
    branchId: 'field',
    tier: 0,
    title: 'Магнитное Поле',
    description: 'Опыт, золото и кристаллы притягиваются с большего расстояния.',
    icon: Icons.radar,
    color: Colors.cyanAccent,
    stat: GlobalTalentStat.magnet,
    maxLevel: 8,
    baseGoldCost: 320,
    goldCostStep: 170,
    valuePerLevel: 22,
    valueSuffix: 'px',
    treeX: 0.50,
    treeY: 0.08,
  ),
  GlobalTalentDef(
    id: 'collector_web',
    branchId: 'field',
    tier: 1,
    prerequisiteId: 'magnet_field',
    title: 'Сеть Сборщика',
    description: 'Еще сильнее расширяет сбор, чтобы не оставлять опыт позади.',
    icon: Icons.hub,
    color: Colors.tealAccent,
    stat: GlobalTalentStat.magnet,
    maxLevel: 8,
    baseGoldCost: 560,
    goldCostStep: 210,
    valuePerLevel: 18,
    valueSuffix: 'px',
    treeX: 0.24,
    treeY: 0.35,
  ),
  GlobalTalentDef(
    id: 'supply_frequency',
    branchId: 'field',
    tier: 1,
    prerequisiteId: 'magnet_field',
    title: 'Частота Усилений',
    description: 'Враги чаще роняют временные усиления во время забега.',
    icon: Icons.flash_on,
    color: Colors.amberAccent,
    stat: GlobalTalentStat.powerUps,
    maxLevel: 8,
    baseGoldCost: 620,
    goldCostStep: 250,
    valuePerLevel: 9,
    treeX: 0.76,
    treeY: 0.35,
  ),
  GlobalTalentDef(
    id: 'orbital_pickup',
    branchId: 'field',
    tier: 2,
    prerequisiteId: 'collector_web',
    title: 'Орбитальный Подбор',
    description: 'Награды и опыт начинают тянуться к герою почти с края экрана.',
    icon: Icons.public,
    color: Colors.cyanAccent,
    stat: GlobalTalentStat.magnet,
    maxLevel: 6,
    baseGoldCost: 940,
    goldCostStep: 300,
    valuePerLevel: 26,
    valueSuffix: 'px',
    treeX: 0.28,
    treeY: 0.66,
  ),
  GlobalTalentDef(
    id: 'signal_booster',
    branchId: 'field',
    tier: 2,
    prerequisiteId: 'supply_frequency',
    title: 'Усилитель Сигнала',
    description: 'Повышает шанс усилений, чтобы забег чаще давал всплески силы.',
    icon: Icons.online_prediction,
    color: Colors.amberAccent,
    stat: GlobalTalentStat.powerUps,
    maxLevel: 6,
    baseGoldCost: 1010,
    goldCostStep: 320,
    valuePerLevel: 7,
    treeX: 0.72,
    treeY: 0.66,
  ),
  GlobalTalentDef(
    id: 'drop_synchronizer',
    branchId: 'field',
    tier: 3,
    prerequisiteId: 'signal_booster',
    title: 'Синхронизатор Дропа',
    description: 'Финальный узел поля: временные усиления появляются намного чаще.',
    icon: Icons.flash_on,
    color: Colors.amberAccent,
    stat: GlobalTalentStat.powerUps,
    maxLevel: 4,
    baseGoldCost: 1450,
    goldCostStep: 460,
    valuePerLevel: 10,
    treeX: 0.50,
    treeY: 0.92,
  ),
];

GlobalTalentDef globalTalentById(String id) => globalTalentDatabase.firstWhere(
  (talent) => talent.id == id,
  orElse: () => globalTalentDatabase.first,
);

GlobalTalentBranchDef globalTalentBranchById(String id) =>
    globalTalentBranches.firstWhere(
      (branch) => branch.id == id,
      orElse: () => globalTalentBranches.first,
    );

List<GlobalTalentDef> globalTalentsForBranch(String branchId) =>
    globalTalentDatabase
        .where((talent) => talent.branchId == branchId)
        .toList()
      ..sort((a, b) {
        final tier = a.tier.compareTo(b.tier);
        if (tier != 0) return tier;
        final y = a.treeY.compareTo(b.treeY);
        if (y != 0) return y;
        return a.treeX.compareTo(b.treeX);
      });
