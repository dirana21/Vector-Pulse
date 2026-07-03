import 'package:flutter/material.dart';

enum ActiveSkillType {
  vanguardProtocol,
  phantomShift,
  droneSwarm,
  teslaCrown,
  solarFlare,
  gravityLock,
  discStorm,
  bastionWall,
  oracleMark,
  vectorBurst,
  orbitalSurge,
  quasarVolley,
  minefield,
  chronosField,
  meteorCommand,
  valkyrieSalvo,
  obsidianFortress,
}

class ActiveSkillDef {
  final ActiveSkillType type;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final double cooldown;
  final double basePower;
  final double baseDuration;

  const ActiveSkillDef({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.cooldown,
    required this.basePower,
    this.baseDuration = 0,
  });
}

const activeSkillDatabase = <ActiveSkillType, ActiveSkillDef>{
  ActiveSkillType.vanguardProtocol: ActiveSkillDef(
    type: ActiveSkillType.vanguardProtocol,
    name: 'КОМАНДНЫЙ ПЕРЕХВАТ',
    description: 'Фронтальный щит копит удар и выпускает тяжелую шрапнель.',
    icon: Icons.security,
    color: Colors.cyanAccent,
    cooldown: 28,
    basePower: 1,
    baseDuration: 6,
  ),
  ActiveSkillType.phantomShift: ActiveSkillDef(
    type: ActiveSkillType.phantomShift,
    name: 'МЕЖДУ КАДРАМИ',
    description: 'Цепной телепорт по ближайшим врагам с эхо-взмахами глефы.',
    icon: Icons.blur_on,
    color: Colors.purpleAccent,
    cooldown: 18,
    basePower: 130,
    baseDuration: 2,
  ),
  ActiveSkillType.droneSwarm: ActiveSkillDef(
    type: ActiveSkillType.droneSwarm,
    name: 'УЛЕЙ-СБОРКА',
    description: 'Дроны строятся вокруг якоря и превращаются в турель.',
    icon: Icons.hub,
    color: Colors.greenAccent,
    cooldown: 24,
    basePower: 65,
  ),
  ActiveSkillType.teslaCrown: ActiveSkillDef(
    type: ActiveSkillType.teslaCrown,
    name: 'ЖИВОЙ КОНТУР',
    description: 'Герой рисует кабель, который замыкается смертоносной сетью.',
    icon: Icons.electric_bolt,
    color: Colors.amberAccent,
    cooldown: 22,
    basePower: 160,
  ),
  ActiveSkillType.solarFlare: ActiveSkillDef(
    type: ActiveSkillType.solarFlare,
    name: 'ПРОТУБЕРАНЕЦ',
    description: 'Вращающийся огненный луч выжигает арену и поджигает врагов.',
    icon: Icons.wb_sunny,
    color: Colors.deepOrangeAccent,
    cooldown: 25,
    basePower: 180,
  ),
  ActiveSkillType.gravityLock: ActiveSkillDef(
    type: ActiveSkillType.gravityLock,
    name: 'ДВОЙНАЯ СИНГУЛЯРНОСТЬ',
    description: 'Две черные дыры сходятся, стягивая врагов к коллапсу.',
    icon: Icons.blur_circular,
    color: Color(0xFFB388FF),
    cooldown: 27,
    basePower: 145,
  ),
  ActiveSkillType.discStorm: ActiveSkillDef(
    type: ActiveSkillType.discStorm,
    name: 'ИДЕАЛЬНЫЙ УГОЛ',
    description: 'Один мега-диск рождает новые диски при каждом отскоке.',
    icon: Icons.album,
    color: Colors.pinkAccent,
    cooldown: 23,
    basePower: 70,
  ),
  ActiveSkillType.bastionWall: ActiveSkillDef(
    type: ActiveSkillType.bastionWall,
    name: 'КОНТРФОРС',
    description: 'Купол поглощает удары, а затем взрывается отдачей.',
    icon: Icons.shield,
    color: Color(0xFF69F0AE),
    cooldown: 32,
    basePower: 55,
    baseDuration: 8,
  ),
  ActiveSkillType.oracleMark: ActiveSkillDef(
    type: ActiveSkillType.oracleMark,
    name: 'ПРИГОВОР',
    description:
        'Метка на самой крепкой цели вызывает орбитальный луч с оверкиллом.',
    icon: Icons.remove_red_eye,
    color: Color(0xFF40C4FF),
    cooldown: 20,
    basePower: 420,
  ),
  ActiveSkillType.vectorBurst: ActiveSkillDef(
    type: ActiveSkillType.vectorBurst,
    name: 'РАЗРЫВ ТРАЕКТОРИИ',
    description: 'Разгонные врата усиливают и дублируют дружеские снаряды.',
    icon: Icons.navigation,
    color: Color(0xFF00E5FF),
    cooldown: 19,
    basePower: 90,
  ),
  ActiveSkillType.orbitalSurge: ActiveSkillDef(
    type: ActiveSkillType.orbitalSurge,
    name: 'ПАРАД СПУТНИКОВ',
    description: 'Орбиты улетают наружу и возвращаются режущими тросами.',
    icon: Icons.public,
    color: Color(0xFF76FF03),
    cooldown: 22,
    basePower: 150,
  ),
  ActiveSkillType.quasarVolley: ActiveSkillDef(
    type: ActiveSkillType.quasarVolley,
    name: 'АККРЕЦИОННЫЙ ДЖЕТ',
    description: 'Заряжает ядро и выпускает широкий плазменный луч.',
    icon: Icons.flash_on,
    color: Color(0xFFFFEA00),
    cooldown: 20,
    basePower: 78,
  ),
  ActiveSkillType.minefield: ActiveSkillDef(
    type: ActiveSkillType.minefield,
    name: 'САПЕРНАЯ СЕТКА',
    description: 'Мины-узлы соединяются лазерными растяжками и детонируют.',
    icon: Icons.warning_amber,
    color: Color(0xFFFF5252),
    cooldown: 25,
    basePower: 1,
  ),
  ActiveSkillType.chronosField: ActiveSkillDef(
    type: ActiveSkillType.chronosField,
    name: 'СЕКУНДНАЯ ПЕТЛЯ',
    description:
        'Враги получают тени прошлого, по которым можно бить усиленным уроном.',
    icon: Icons.hourglass_top,
    color: Color(0xFFB2FF59),
    cooldown: 30,
    basePower: 1,
    baseDuration: 7,
  ),
  ActiveSkillType.meteorCommand: ActiveSkillDef(
    type: ActiveSkillType.meteorCommand,
    name: 'ТЕКТОНИЧЕСКИЙ ПРИКАЗ',
    description: 'Три лавовые трещины расходятся от героя и удерживают врагов.',
    icon: Icons.public_off,
    color: Color(0xFFFF1744),
    cooldown: 28,
    basePower: 1,
  ),
  ActiveSkillType.valkyrieSalvo: ActiveSkillDef(
    type: ActiveSkillType.valkyrieSalvo,
    name: 'ОГНЕВАЯ ПОЗИЦИЯ',
    description: 'Герой замирает и превращает рельсотрон в турель.',
    icon: Icons.linear_scale,
    color: Color(0xFFB0BEC5),
    cooldown: 24,
    basePower: 260,
  ),
  ActiveSkillType.obsidianFortress: ActiveSkillDef(
    type: ActiveSkillType.obsidianFortress,
    name: 'ЧЕРНАЯ ЦИТАДЕЛЬ',
    description:
        'Кольцо шипов запирает позицию и взрывается пронзающими осколками.',
    icon: Icons.landscape,
    color: Color(0xFFFFAB40),
    cooldown: 27,
    basePower: 1,
  ),
};
