import 'dart:math';

import 'package:vector_pulse/domain/models/exp_drop.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';

enum ChestRarity { common, epic, legendary }

extension ChestRarityRules on ChestRarity {
  int get rewardSlots {
    switch (this) {
      case ChestRarity.common:
        return 1;
      case ChestRarity.epic:
        return 3;
      case ChestRarity.legendary:
        return 5;
    }
  }

  String get title {
    switch (this) {
      case ChestRarity.common:
        return 'Обычный сундук';
      case ChestRarity.epic:
        return 'Эпический сундук';
      case ChestRarity.legendary:
        return 'Легендарный сундук';
    }
  }
}

class ChestDrop extends MapObject {
  ChestDrop({required super.position, required super.uniqueId}) {
    life = 45.0;
  }
}

enum ChestRewardKind { upgrade, gold, crystals }

class ChestReward {
  final ChestRewardKind kind;
  final Upgrade? upgrade;
  final int amount;

  const ChestReward._({
    required this.kind,
    this.upgrade,
    this.amount = 0,
  });

  const ChestReward.upgrade(Upgrade upgrade)
    : this._(kind: ChestRewardKind.upgrade, upgrade: upgrade);

  const ChestReward.gold(int amount)
    : this._(kind: ChestRewardKind.gold, amount: amount);

  const ChestReward.crystals(int amount)
    : this._(kind: ChestRewardKind.crystals, amount: amount);
}

class ChestOpening {
  final ChestRarity rarity;
  final List<ChestReward> rewards;
  final int seed;

  const ChestOpening({
    required this.rarity,
    required this.rewards,
    required this.seed,
  });
}

ChestRarity rollChestRarity(Random random) {
  final roll = random.nextDouble();
  if (roll < 0.055) return ChestRarity.legendary;
  if (roll < 0.245) return ChestRarity.epic;
  return ChestRarity.common;
}
