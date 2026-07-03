import 'package:flutter/material.dart';

enum WeaponType {
  pulse,
  orbital,
  plasma,
  mine,
  laser,
  shrapnel,
  aura,
  lightning,
  boomerang,
  blackHole,
  flamethrower,
  meteor,
  railgun,
  bounceDisc,
  spikeTrail,
  bladeSweep,
  droneSummon,
  vectorCannon,
  superPulse,
  plasmaSaw,
  quantumRockets,
  voidMines,
  hyperLaser,
  flakCannon,
  zeroAura,
  teslaStorm,
  chronosBlades,
  supernovaCollapse,
  hellfireJet,
  starfall,
  doomsdayRailgun,
  glitchDisc,
  obsidianSpikes,
  phantomReaper,
  carrierCore,
  vectorLance,
}

class WeaponInfo {
  final WeaponType type;
  final String name;
  final IconData icon;
  final Color color;

  WeaponInfo(this.type, this.name, this.icon, this.color);
}

final Map<WeaponType, WeaponInfo> weaponDatabase = {
  WeaponType.pulse: WeaponInfo(
    WeaponType.pulse,
    'Импульс',
    Icons.wifi_tethering,
    Colors.purpleAccent,
  ),
  WeaponType.orbital: WeaponInfo(
    WeaponType.orbital,
    'Орбита',
    Icons.rotate_right,
    Colors.greenAccent,
  ),
  WeaponType.plasma: WeaponInfo(
    WeaponType.plasma,
    'Плазма',
    Icons.flash_on,
    Colors.yellowAccent,
  ),
  WeaponType.mine: WeaponInfo(
    WeaponType.mine,
    'Мины',
    Icons.dangerous,
    Colors.redAccent,
  ),
  WeaponType.laser: WeaponInfo(
    WeaponType.laser,
    'Лазер',
    Icons.vertical_align_center,
    Colors.blueAccent,
  ),
  WeaponType.shrapnel: WeaponInfo(
    WeaponType.shrapnel,
    'Шрапнель',
    Icons.scatter_plot,
    Colors.white,
  ),
  WeaponType.aura: WeaponInfo(
    WeaponType.aura,
    'Аура',
    Icons.radio_button_unchecked,
    Colors.tealAccent,
  ),
  WeaponType.lightning: WeaponInfo(
    WeaponType.lightning,
    'Молния',
    Icons.electric_bolt,
    Colors.amberAccent,
  ),
  WeaponType.boomerang: WeaponInfo(
    WeaponType.boomerang,
    'Бумеранг',
    Icons.loop,
    Colors.lightGreenAccent,
  ),
  WeaponType.blackHole: WeaponInfo(
    WeaponType.blackHole,
    'Колодец',
    Icons.brightness_low,
    Colors.deepPurple,
  ),
  WeaponType.flamethrower: WeaponInfo(
    WeaponType.flamethrower,
    'Огнемет',
    Icons.local_fire_department,
    Colors.orange,
  ),
  WeaponType.meteor: WeaponInfo(
    WeaponType.meteor,
    'Метеор',
    Icons.gavel,
    Colors.red,
  ),
  WeaponType.railgun: WeaponInfo(
    WeaponType.railgun,
    'Рельсотрон',
    Icons.linear_scale,
    Colors.white24,
  ),
  WeaponType.bounceDisc: WeaponInfo(
    WeaponType.bounceDisc,
    'Диск',
    Icons.album,
    Colors.pinkAccent,
  ),
  WeaponType.spikeTrail: WeaponInfo(
    WeaponType.spikeTrail,
    'Шипы',
    Icons.grid_view,
    Colors.brown,
  ),
  WeaponType.bladeSweep: WeaponInfo(
    WeaponType.bladeSweep,
    'Глефа',
    Icons.refresh,
    Colors.lightBlue,
  ),
  WeaponType.droneSummon: WeaponInfo(
    WeaponType.droneSummon,
    'Дрон',
    Icons.android,
    Colors.lightGreen,
  ),
  WeaponType.vectorCannon: WeaponInfo(
    WeaponType.vectorCannon,
    'Векторная пушка',
    Icons.navigation,
    Color(0xFF00E5FF),
  ),

  WeaponType.superPulse: WeaponInfo(
    WeaponType.superPulse,
    'Нейро-Пульс',
    Icons.brightness_high,
    Colors.purpleAccent,
  ),
  WeaponType.plasmaSaw: WeaponInfo(
    WeaponType.plasmaSaw,
    'Плазма-Пила',
    Icons.settings,
    Colors.deepOrange,
  ),
  WeaponType.quantumRockets: WeaponInfo(
    WeaponType.quantumRockets,
    'Квант-Ракеты',
    Icons.rocket_launch,
    Colors.redAccent,
  ),
  WeaponType.voidMines: WeaponInfo(
    WeaponType.voidMines,
    'Синг-Мины',
    Icons.adjust,
    Colors.purpleAccent,
  ),
  WeaponType.hyperLaser: WeaponInfo(
    WeaponType.hyperLaser,
    'Гиперлуч',
    Icons.biotech,
    Colors.blueAccent,
  ),
  WeaponType.flakCannon: WeaponInfo(
    WeaponType.flakCannon,
    'Зенитка',
    Icons.grain,
    Colors.white,
  ),
  WeaponType.zeroAura: WeaponInfo(
    WeaponType.zeroAura,
    'Абс. Ноль',
    Icons.ac_unit,
    Colors.lightBlueAccent,
  ),
  WeaponType.teslaStorm: WeaponInfo(
    WeaponType.teslaStorm,
    'Тесла-Шторм',
    Icons.bolt,
    Colors.amberAccent,
  ),
  WeaponType.chronosBlades: WeaponInfo(
    WeaponType.chronosBlades,
    'Хроно-Клинки',
    Icons.hourglass_full,
    Colors.lightGreenAccent,
  ),
  WeaponType.supernovaCollapse: WeaponInfo(
    WeaponType.supernovaCollapse,
    'Коллапс',
    Icons.blur_circular,
    Colors.deepPurple,
  ),
  WeaponType.hellfireJet: WeaponInfo(
    WeaponType.hellfireJet,
    'Адский Огонь',
    Icons.fireplace,
    Colors.orange,
  ),
  WeaponType.starfall: WeaponInfo(
    WeaponType.starfall,
    'Армагеддон',
    Icons.public_off,
    Colors.red,
  ),
  WeaponType.doomsdayRailgun: WeaponInfo(
    WeaponType.doomsdayRailgun,
    'Луч Рока',
    Icons.reorder,
    Colors.blueGrey,
  ),
  WeaponType.glitchDisc: WeaponInfo(
    WeaponType.glitchDisc,
    'Фрактал-Диск',
    Icons.layers,
    Colors.pinkAccent,
  ),
  WeaponType.obsidianSpikes: WeaponInfo(
    WeaponType.obsidianSpikes,
    'Баррикады',
    Icons.gavel,
    Colors.brown,
  ),
  WeaponType.phantomReaper: WeaponInfo(
    WeaponType.phantomReaper,
    'Жнец',
    Icons.vignette,
    Colors.lightBlue,
  ),
  WeaponType.carrierCore: WeaponInfo(
    WeaponType.carrierCore,
    'Авианосец',
    Icons.hub,
    Colors.green,
  ),
  WeaponType.vectorLance: WeaponInfo(
    WeaponType.vectorLance,
    'Векторное копьё',
    Icons.double_arrow,
    Color(0xFF18FFFF),
  ),
};
