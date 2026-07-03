import 'package:flutter/material.dart';
import 'package:vector_pulse/domain/models/character.dart';

enum ShopSection { free, crystals, heroes, skins, bundles, boosts }

enum ShopPriceType { free, ad, gold, crystals, money }

class ShopReward {
  final int gold;
  final int crystals;
  final int heroTickets;
  final int goldBoostRuns;
  final int masteryBoostRuns;

  const ShopReward({
    this.gold = 0,
    this.crystals = 0,
    this.heroTickets = 0,
    this.goldBoostRuns = 0,
    this.masteryBoostRuns = 0,
  });

  bool get isEmpty =>
      gold == 0 &&
      crystals == 0 &&
      heroTickets == 0 &&
      goldBoostRuns == 0 &&
      masteryBoostRuns == 0;
}

class ShopItemDef {
  final String id;
  final ShopSection section;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final ShopPriceType priceType;
  final int goldPrice;
  final int crystalPrice;
  final String moneyLabel;
  final bool oneTime;
  final bool daily;
  final String? heroName;
  final String? skinId;
  final ShopReward reward;

  const ShopItemDef({
    required this.id,
    required this.section,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.priceType,
    this.goldPrice = 0,
    this.crystalPrice = 0,
    this.moneyLabel = '',
    this.oneTime = false,
    this.daily = false,
    this.heroName,
    this.skinId,
    this.reward = const ShopReward(),
  });
}

class ShopSectionStyle {
  final String title;
  final IconData icon;
  final Color color;

  const ShopSectionStyle({
    required this.title,
    required this.icon,
    required this.color,
  });
}

const Map<ShopSection, ShopSectionStyle> shopSectionStyles = {
  ShopSection.free: ShopSectionStyle(
    title: 'БЕСПЛАТНО',
    icon: Icons.card_giftcard,
    color: Colors.greenAccent,
  ),
  ShopSection.crystals: ShopSectionStyle(
    title: 'АЛМАЗЫ',
    icon: Icons.diamond,
    color: Colors.purpleAccent,
  ),
  ShopSection.heroes: ShopSectionStyle(
    title: 'ГЕРОИ',
    icon: Icons.people,
    color: Colors.cyanAccent,
  ),
  ShopSection.skins: ShopSectionStyle(
    title: 'СКИНЫ',
    icon: Icons.auto_awesome,
    color: Colors.pinkAccent,
  ),
  ShopSection.bundles: ShopSectionStyle(
    title: 'НАБОРЫ',
    icon: Icons.workspace_premium,
    color: Colors.amberAccent,
  ),
  ShopSection.boosts: ShopSectionStyle(
    title: 'УСИЛЕНИЯ',
    icon: Icons.bolt,
    color: Colors.lightGreenAccent,
  ),
};

List<ShopItemDef> buildShopCatalog() {
  final heroItems = gameCharacters.where((hero) => hero.price > 0).map((hero) {
    return ShopItemDef(
      id: 'hero_${hero.name}',
      section: ShopSection.heroes,
      title: hero.name,
      subtitle: '${hero.role} · ${hero.weaponName}',
      icon: hero.icon,
      color: hero.color,
      priceType: ShopPriceType.gold,
      goldPrice: hero.price,
      heroName: hero.name,
    );
  });

  return [
    const ShopItemDef(
      id: 'daily_pulse',
      section: ShopSection.free,
      title: 'Ежедневный импульс',
      subtitle: '300 золота и 2 алмаза',
      icon: Icons.calendar_month,
      color: Colors.greenAccent,
      priceType: ShopPriceType.free,
      daily: true,
      reward: ShopReward(gold: 300, crystals: 2),
    ),
    const ShopItemDef(
      id: 'ad_crystals',
      section: ShopSection.free,
      title: 'Рекламный заряд',
      subtitle: '5 алмазов за просмотр',
      icon: Icons.play_circle_fill,
      color: Colors.purpleAccent,
      priceType: ShopPriceType.ad,
      reward: ShopReward(crystals: 5),
    ),
    const ShopItemDef(
      id: 'crystal_to_gold',
      section: ShopSection.free,
      title: 'Боевой обмен',
      subtitle: '1 алмаз превращается в 100 золота',
      icon: Icons.currency_exchange,
      color: Colors.amberAccent,
      priceType: ShopPriceType.crystals,
      crystalPrice: 1,
      reward: ShopReward(gold: 100),
    ),
    const ShopItemDef(
      id: 'crystals_30',
      section: ShopSection.crystals,
      title: 'Малая связка',
      subtitle: '30 алмазов для первых покупок',
      icon: Icons.diamond,
      color: Colors.purpleAccent,
      priceType: ShopPriceType.money,
      moneyLabel: '0.99 \$',
      reward: ShopReward(crystals: 30),
    ),
    const ShopItemDef(
      id: 'crystals_80',
      section: ShopSection.crystals,
      title: 'Боевой запас',
      subtitle: '80 алмазов для скинов и билетов',
      icon: Icons.diamond_outlined,
      color: Color(0xFFB388FF),
      priceType: ShopPriceType.money,
      moneyLabel: '2.49 \$',
      reward: ShopReward(crystals: 80),
    ),
    const ShopItemDef(
      id: 'crystals_180',
      section: ShopSection.crystals,
      title: 'Плазменный сейф',
      subtitle: '180 алмазов с сильным запасом',
      icon: Icons.all_inclusive,
      color: Color(0xFF7C4DFF),
      priceType: ShopPriceType.money,
      moneyLabel: '4.99 \$',
      reward: ShopReward(crystals: 180),
    ),
    const ShopItemDef(
      id: 'crystals_420',
      section: ShopSection.crystals,
      title: 'Квантовый банк',
      subtitle: '420 алмазов для полной базы',
      icon: Icons.hub,
      color: Color(0xFFFF2BD6),
      priceType: ShopPriceType.money,
      moneyLabel: '9.99 \$',
      reward: ShopReward(crystals: 420),
    ),
    ...heroItems,
    const ShopItemDef(
      id: 'starter_bundle',
      section: ShopSection.bundles,
      title: 'Стартовый контракт',
      subtitle: 'Золото, алмазы, билет героя и ускорители',
      icon: Icons.rocket_launch,
      color: Colors.cyanAccent,
      priceType: ShopPriceType.money,
      moneyLabel: '1.99 \$',
      oneTime: true,
      reward: ShopReward(
        gold: 1500,
        crystals: 25,
        heroTickets: 1,
        goldBoostRuns: 2,
        masteryBoostRuns: 2,
      ),
    ),
    const ShopItemDef(
      id: 'hunter_bundle',
      section: ShopSection.bundles,
      title: 'Охотник за боссами',
      subtitle: 'Алмазы и усиление мастерства',
      icon: Icons.gps_fixed,
      color: Colors.redAccent,
      priceType: ShopPriceType.money,
      moneyLabel: '3.99 \$',
      reward: ShopReward(crystals: 70, masteryBoostRuns: 4),
    ),
    const ShopItemDef(
      id: 'architect_bundle',
      section: ShopSection.bundles,
      title: 'Архитектор базы',
      subtitle: 'Два билета героя и крупный алмазный запас',
      icon: Icons.account_tree,
      color: Colors.amberAccent,
      priceType: ShopPriceType.money,
      moneyLabel: '6.99 \$',
      oneTime: true,
      reward: ShopReward(crystals: 120, heroTickets: 2, goldBoostRuns: 4),
    ),
    const ShopItemDef(
      id: 'hero_ticket',
      section: ShopSection.boosts,
      title: 'Билет героя',
      subtitle: 'Открывает любого закрытого героя',
      icon: Icons.confirmation_number,
      color: Colors.cyanAccent,
      priceType: ShopPriceType.crystals,
      crystalPrice: 50,
      reward: ShopReward(heroTickets: 1),
    ),
    const ShopItemDef(
      id: 'gold_boost_3',
      section: ShopSection.boosts,
      title: 'Золотой резонатор',
      subtitle: 'x2 золото на 3 следующих забега',
      icon: Icons.monetization_on,
      color: Colors.amberAccent,
      priceType: ShopPriceType.crystals,
      crystalPrice: 18,
      reward: ShopReward(goldBoostRuns: 3),
    ),
    const ShopItemDef(
      id: 'mastery_boost_3',
      section: ShopSection.boosts,
      title: 'Тактическая память',
      subtitle: 'x2 мастерство на 3 следующих забега',
      icon: Icons.psychology,
      color: Colors.lightGreenAccent,
      priceType: ShopPriceType.crystals,
      crystalPrice: 22,
      reward: ShopReward(masteryBoostRuns: 3),
    ),
  ];
}
