import 'package:flutter/material.dart';

class HeroSkinDef {
  final String id;
  final String heroName;
  final String name;
  final String subtitle;
  final Color color;
  final IconData icon;
  final int priceCrystals;

  String get sheetPath => 'assets/skins/$id.png';

  const HeroSkinDef({
    required this.id,
    required this.heroName,
    required this.name,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.priceCrystals,
  });
}

const List<HeroSkinDef> heroSkins = [
  HeroSkinDef(
    id: 'skin_vanguard_matrix',
    heroName: 'АВАНГАРД',
    name: 'Матрица Перехвата',
    subtitle: 'Холодный неон командного щита',
    color: Color(0xFF18FFFF),
    icon: Icons.grid_4x4,
    priceCrystals: 18,
  ),
  HeroSkinDef(
    id: 'skin_phantom_void',
    heroName: 'ФАНТОМ',
    name: 'Нулевой След',
    subtitle: 'Темный след для быстрых рывков',
    color: Color(0xFFEA80FC),
    icon: Icons.blur_on,
    priceCrystals: 24,
  ),
  HeroSkinDef(
    id: 'skin_helios_core',
    heroName: 'ГЕЛИОС',
    name: 'Ядро Солнца',
    subtitle: 'Горячая броня огневого штурма',
    color: Color(0xFFFF6D00),
    icon: Icons.local_fire_department,
    priceCrystals: 28,
  ),
  HeroSkinDef(
    id: 'skin_ricochet_prism',
    heroName: 'РИКОШЕТ',
    name: 'Призма Углов',
    subtitle: 'Яркий контур для отскоков',
    color: Color(0xFFFF4081),
    icon: Icons.change_history,
    priceCrystals: 32,
  ),
  HeroSkinDef(
    id: 'skin_vector_neon',
    heroName: 'ВЕКТОР',
    name: 'Неоновый Разгон',
    subtitle: 'Сверхчеткая траектория движения',
    color: Color(0xFF00E5FF),
    icon: Icons.near_me,
    priceCrystals: 36,
  ),
  HeroSkinDef(
    id: 'skin_valkyrie_chrome',
    heroName: 'ВАЛЬКИРИЯ',
    name: 'Хромовый Залп',
    subtitle: 'Стальной блеск рельсотрона',
    color: Color(0xFFE1F5FE),
    icon: Icons.linear_scale,
    priceCrystals: 40,
  ),
  HeroSkinDef(
    id: 'skin_obsidian_lava',
    heroName: 'ОБСИДИАН',
    name: 'Лавовый Бастион',
    subtitle: 'Тяжелая броня с живым жаром',
    color: Color(0xFFFFAB40),
    icon: Icons.landscape,
    priceCrystals: 46,
  ),
  HeroSkinDef(
    id: 'skin_technomancer_hive',
    heroName: 'ТЕХНОМАНТ',
    name: 'Улей Нанитов',
    subtitle: 'Кислотно-зеленое ядро с роем дронов',
    color: Color(0xFF64FFDA),
    icon: Icons.memory,
    priceCrystals: 26,
  ),
  HeroSkinDef(
    id: 'skin_terawatt_storm',
    heroName: 'ТЕРАВАТТ',
    name: 'Штормовой Контур',
    subtitle: 'Белая молния и золотой перегруз',
    color: Color(0xFFFFD740),
    icon: Icons.electric_bolt,
    priceCrystals: 26,
  ),
  HeroSkinDef(
    id: 'skin_singular_event',
    heroName: 'СИНГУЛЯР',
    name: 'Горизонт Событий',
    subtitle: 'Фиолетовая гравитация с холодным свечением',
    color: Color(0xFF7C4DFF),
    icon: Icons.blur_circular,
    priceCrystals: 30,
  ),
  HeroSkinDef(
    id: 'skin_bastion_emerald',
    heroName: 'БАСТИОН',
    name: 'Изумрудный Купол',
    subtitle: 'Тяжелая защитная оболочка с мягким зеленым ореолом',
    color: Color(0xFF00E676),
    icon: Icons.shield,
    priceCrystals: 34,
  ),
  HeroSkinDef(
    id: 'skin_oracle_sapphire',
    heroName: 'ОРАКУЛ',
    name: 'Сапфировый Прицел',
    subtitle: 'Синий лазерный глаз для точных казней',
    color: Color(0xFF448AFF),
    icon: Icons.remove_red_eye,
    priceCrystals: 34,
  ),
  HeroSkinDef(
    id: 'skin_orbiter_jade',
    heroName: 'ОРБИТЕР',
    name: 'Нефритовая Орбита',
    subtitle: 'Кислотный след спутников и мягкое кольцевое сияние',
    color: Color(0xFFB2FF59),
    icon: Icons.public,
    priceCrystals: 36,
  ),
  HeroSkinDef(
    id: 'skin_quasar_gamma',
    heroName: 'КВАЗАР',
    name: 'Гамма-Вспышка',
    subtitle: 'Желто-белый плазменный разряд высокой яркости',
    color: Color(0xFFFFFF00),
    icon: Icons.flash_on,
    priceCrystals: 38,
  ),
  HeroSkinDef(
    id: 'skin_sapper_hazard',
    heroName: 'САПЁР',
    name: 'Опасный Контур',
    subtitle: 'Красная броня сапера с аварийными всполохами',
    color: Color(0xFFFF1744),
    icon: Icons.warning_amber,
    priceCrystals: 38,
  ),
  HeroSkinDef(
    id: 'skin_chronos_afterimage',
    heroName: 'ХРОНОС',
    name: 'Послеслед Времени',
    subtitle: 'Лаймовый след, будто герой движется между секундами',
    color: Color(0xFFCCFF90),
    icon: Icons.hourglass_top,
    priceCrystals: 40,
  ),
  HeroSkinDef(
    id: 'skin_atlas_impact',
    heroName: 'АТЛАС',
    name: 'Метеоритный Разлом',
    subtitle: 'Алый корпус с раскаленными трещинами удара',
    color: Color(0xFFFF3D00),
    icon: Icons.public_off,
    priceCrystals: 42,
  ),
];

HeroSkinDef? heroSkinById(String? id) {
  if (id == null || id.isEmpty) return null;
  for (final skin in heroSkins) {
    if (skin.id == id) return skin;
  }
  return null;
}

List<HeroSkinDef> heroSkinsForHero(String heroName) =>
    heroSkins.where((skin) => skin.heroName == heroName).toList();
