import 'package:flutter/material.dart';


abstract class MapObject {
  Offset position;
  bool isMagnetic = false;
  double life = 30.0;
  final String uniqueId; 

  MapObject({required this.position, required this.uniqueId});
}

class ExpDrop extends MapObject {
  int value;
  ExpDrop({required super.position, required super.uniqueId, this.value = 1});
}

class GoldDrop extends MapObject {
  int value;
  GoldDrop({required super.position, required super.uniqueId, this.value = 5});
}

class CrystalDrop extends MapObject {
  CrystalDrop({required super.position, required super.uniqueId});
}


enum PowerUpType { magnet, nuke, shield, doubleDamage }

class PowerUpItem {
  Offset position;
  final PowerUpType type;
  double life = 15.0;

  PowerUpItem({required this.position, required this.type});
}
