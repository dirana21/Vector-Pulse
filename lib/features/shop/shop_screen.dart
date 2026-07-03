import 'package:flutter/material.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/core/services/rewarded_ad_service.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';
import 'package:vector_pulse/domain/models/shop_item.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final List<ShopItemDef> _items = buildShopCatalog();
  String? _busyItemId;

  Future<void> _handleItem(ShopItemDef item) async {
    if (_busyItemId != null || !_canAct(item)) return;
    setState(() => _busyItemId = item.id);

    var success = false;
    var message = '';

    if (item.daily) {
      success = await SaveSystem.claimDailyGift(
        gold: item.reward.gold,
        crystals: item.reward.crystals,
      );
      message = success ? context.tr('daily_received') : context.tr('daily_taken');
    } else if (item.id == 'ad_crystals') {
      final rewarded = await RewardedAdService.showCrystalRewardAd();
      if (rewarded) {
        await _grantReward(item.reward);
        success = true;
        message = '+${item.reward.crystals} ${context.tr('diamonds')}';
      } else {
        message = context.tr('ad_incomplete');
      }
    } else if (item.id == 'crystal_to_gold') {
      success = await SaveSystem.exchangeCrystalForGold();
      message = success
          ? context.tr('exchange_success')
          : context.tr('not_enough_diamonds');
    } else if (item.heroName != null) {
      final heroName = item.heroName!;
      if (SaveSystem.unlockedCharacters.contains(heroName)) {
        success = false;
        message = '${context.lt(heroName)} ${context.tr('opened').toLowerCase()}.';
      } else if (SaveSystem.heroTickets > 0) {
        final spent = await SaveSystem.spendHeroTicket();
        if (spent) {
          await SaveSystem.unlockCharacter(heroName);
          success = true;
          message = '${context.lt(heroName)} ${context.tr('opened').toLowerCase()}.';
        }
      } else {
        success = await SaveSystem.buyCharacter(heroName, item.goldPrice);
        message = success
            ? '${context.lt(heroName)} ${context.tr('opened').toLowerCase()}.'
            : context.tr('not_enough_gold');
      }
    } else if (item.skinId != null) {
      final skin = heroSkinById(item.skinId);
      if (skin == null) {
        message = context.tr('missing');
      } else if (SaveSystem.ownsSkin(skin.id)) {
        success = await SaveSystem.equipSkin(skin.heroName, skin.id);
        message = success ? '${context.lt(skin.name)} ${context.tr('equipped').toLowerCase()}.' : context.tr('not_enough_diamonds');
      } else {
        final paid = await SaveSystem.spendCrystals(skin.priceCrystals);
        if (paid) {
          await SaveSystem.unlockSkin(skin.id);
          await SaveSystem.equipSkin(skin.heroName, skin.id);
          success = true;
          message = '${context.lt(skin.name)} ${context.tr('bought').toLowerCase()}.';
        } else {
          message = context.tr('not_enough_diamonds');
        }
      }
    } else {
      success = await _buyGeneric(item);
      message = success
          ? item.priceType == ShopPriceType.money
                ? '${context.lt(item.title)}: ok.'
                : '${context.lt(item.title)}: ${context.tr('claim').toLowerCase()}.'
          : _failureMessage(item);
    }

    if (!mounted) return;
    setState(() => _busyItemId = null);
    _showSnack(message, success);
  }

  Future<bool> _buyGeneric(ShopItemDef item) async {
    if (item.oneTime && SaveSystem.hasPurchasedShopItem(item.id)) {
      return false;
    }

    final paid = switch (item.priceType) {
      ShopPriceType.free => true,
      ShopPriceType.ad => false,
      ShopPriceType.gold => await SaveSystem.spendGold(item.goldPrice),
      ShopPriceType.crystals => await SaveSystem.spendCrystals(
        item.crystalPrice,
      ),
      ShopPriceType.money => true,
    };

    if (!paid) return false;
    await _grantReward(item.reward);
    if (item.oneTime) {
      await SaveSystem.markShopItemPurchased(item.id);
    }
    return true;
  }

  Future<void> _grantReward(ShopReward reward) async {
    if (reward.isEmpty) return;
    await SaveSystem.grantShopReward(
      gold: reward.gold,
      crystals: reward.crystals,
      heroTicketCount: reward.heroTickets,
      goldBoostRunCount: reward.goldBoostRuns,
      masteryBoostRunCount: reward.masteryBoostRuns,
    );
  }

  bool _canAct(ShopItemDef item) {
    if (_busyItemId != null) return false;
    if (item.daily) return SaveSystem.canClaimDailyGift;
    if (item.oneTime && SaveSystem.hasPurchasedShopItem(item.id)) return false;
    if (item.id == 'ad_crystals') return true;
    if (item.id == 'crystal_to_gold') return SaveSystem.globalCrystals >= 1;
    if (item.heroName != null) {
      if (SaveSystem.unlockedCharacters.contains(item.heroName)) return false;
      return SaveSystem.heroTickets > 0 ||
          SaveSystem.globalGold >= item.goldPrice;
    }
    if (item.skinId != null) {
      final skin = heroSkinById(item.skinId);
      if (skin == null) return false;
      if (SaveSystem.isSkinEquipped(skin.heroName, skin.id)) return false;
      return SaveSystem.ownsSkin(skin.id) ||
          SaveSystem.globalCrystals >= skin.priceCrystals;
    }
    return switch (item.priceType) {
      ShopPriceType.free => true,
      ShopPriceType.ad => true,
      ShopPriceType.gold => SaveSystem.globalGold >= item.goldPrice,
      ShopPriceType.crystals => SaveSystem.globalCrystals >= item.crystalPrice,
      ShopPriceType.money => true,
    };
  }

  String _failureMessage(ShopItemDef item) {
    if (item.oneTime && SaveSystem.hasPurchasedShopItem(item.id)) {
      return context.tr('already_bought');
    }
    return switch (item.priceType) {
      ShopPriceType.gold => context.tr('not_enough_gold'),
      ShopPriceType.crystals => context.tr('not_enough_diamonds'),
      _ => context.tr('purchase_failed'),
    };
  }

  void _showSnack(String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success
            ? Colors.greenAccent.shade700
            : Colors.redAccent,
      ),
    );
  }

  List<ShopItemDef> _itemsFor(ShopSection section) =>
      _items.where((item) => item.section == section).toList();

  @override
  Widget build(BuildContext context) {
    final sections = ShopSection.values
        .where((section) => section != ShopSection.skins)
        .toList();
    return DefaultTabController(
      length: sections.length,
      child: Scaffold(
        backgroundColor: const Color(0xFF03050A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF03050A),
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.purpleAccent),
          title: Text(
            context.tr('shop_title'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: Colors.purpleAccent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: [
              for (final section in sections)
                Tab(
                  icon: Icon(shopSectionStyles[section]!.icon),
                  text: context.lt(shopSectionStyles[section]!.title),
                ),
            ],
          ),
        ),
        body: Stack(
          children: [
            const _ShopBackdrop(),
            Column(
              children: [
                _WalletBar(),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final section in sections)
                        _ShopSectionView(
                          items: _itemsFor(section),
                          busyItemId: _busyItemId,
                          canAct: _canAct,
                          actionLabel: _actionLabel,
                          priceIcon: _priceIcon,
                          rewardLabels: _rewardLabels,
                          onTap: _handleItem,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _actionLabel(ShopItemDef item) {
    if (_busyItemId == item.id) {
      return item.priceType == ShopPriceType.ad
          ? context.tr('ad_loading')
          : context.tr('checking');
    }
    if (item.daily && !SaveSystem.canClaimDailyGift) return context.tr('tomorrow');
    if (item.oneTime && SaveSystem.hasPurchasedShopItem(item.id)) {
      return context.tr('bought');
    }
    if (item.heroName != null) {
      if (SaveSystem.unlockedCharacters.contains(item.heroName)) {
        return context.tr('opened');
      }
      if (SaveSystem.heroTickets > 0) return context.tr('hero_ticket');
      return '${item.goldPrice} ${context.tr('gold').toUpperCase()}';
    }
    if (item.skinId != null) {
      final skin = heroSkinById(item.skinId);
      if (skin == null) return context.tr('missing');
      if (SaveSystem.isSkinEquipped(skin.heroName, skin.id)) return context.tr('equipped');
      if (SaveSystem.ownsSkin(skin.id)) return context.tr('equip');
      return '${skin.priceCrystals} ${context.tr('diamonds').toUpperCase()}';
    }
    return switch (item.priceType) {
      ShopPriceType.free => context.tr('claim'),
      ShopPriceType.ad => context.tr('watch'),
      ShopPriceType.gold => '${item.goldPrice} ${context.tr('gold').toUpperCase()}',
      ShopPriceType.crystals => '${item.crystalPrice} ${context.tr('diamonds').toUpperCase()}',
      ShopPriceType.money => item.moneyLabel,
    };
  }

  IconData _priceIcon(ShopItemDef item) {
    if (item.daily) return Icons.card_giftcard;
    if (item.priceType == ShopPriceType.ad) return Icons.play_arrow;
    if (item.heroName != null && SaveSystem.heroTickets > 0) {
      return Icons.confirmation_number;
    }
    if (item.heroName != null) return Icons.monetization_on;
    if (item.skinId != null) {
      final skin = heroSkinById(item.skinId);
      if (skin != null && SaveSystem.ownsSkin(skin.id)) return Icons.checkroom;
      return Icons.diamond;
    }
    return switch (item.priceType) {
      ShopPriceType.free => Icons.card_giftcard,
      ShopPriceType.ad => Icons.play_arrow,
      ShopPriceType.gold => Icons.monetization_on,
      ShopPriceType.crystals => Icons.diamond,
      ShopPriceType.money => Icons.shopping_bag,
    };
  }

  List<String> _rewardLabels(ShopItemDef item) {
    final labels = <String>[];
    if (item.reward.gold > 0) labels.add('+${item.reward.gold} ${context.tr('gold')}');
    if (item.reward.crystals > 0) {
      labels.add('+${item.reward.crystals} ${context.tr('diamonds')}');
    }
    if (item.reward.heroTickets > 0) {
      labels.add('+${item.reward.heroTickets} ${context.tr('ticket')}');
    }
    if (item.reward.goldBoostRuns > 0) {
      labels.add(context.trf('gold_x2', {'value': item.reward.goldBoostRuns}));
    }
    if (item.reward.masteryBoostRuns > 0) {
      labels.add(
        context.trf('mastery_x2', {'value': item.reward.masteryBoostRuns}),
      );
    }
    if (item.heroName != null) labels.add(context.tr('hero'));
    if (item.skinId != null) {
      final skin = heroSkinById(item.skinId);
      if (skin != null) labels.add(context.lt(skin.heroName));
    }
    return labels;
  }
}

class _WalletBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.44),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            _ResourcePill(
              icon: Icons.monetization_on,
              label: '${SaveSystem.globalGold}',
              color: Colors.amberAccent,
            ),
            const SizedBox(width: 8),
            _ResourcePill(
              icon: Icons.diamond,
              label: '${SaveSystem.globalCrystals}',
              color: Colors.purpleAccent,
            ),
            const SizedBox(width: 8),
            _ResourcePill(
              icon: Icons.confirmation_number,
              label: '${SaveSystem.heroTickets}',
              color: Colors.cyanAccent,
            ),
            const SizedBox(width: 8),
            _ResourcePill(
              icon: Icons.bolt,
              label: context.trf('gold_x2', {'value': SaveSystem.goldBoostRuns}),
              color: Colors.lightGreenAccent,
            ),
            const SizedBox(width: 8),
            _ResourcePill(
              icon: Icons.psychology,
              label: context.trf(
                'mastery_x2',
                {'value': SaveSystem.masteryBoostRuns},
              ),
              color: Colors.orangeAccent,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResourcePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _ResourcePill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopSectionView extends StatelessWidget {
  final List<ShopItemDef> items;
  final String? busyItemId;
  final bool Function(ShopItemDef item) canAct;
  final String Function(ShopItemDef item) actionLabel;
  final IconData Function(ShopItemDef item) priceIcon;
  final List<String> Function(ShopItemDef item) rewardLabels;
  final ValueChanged<ShopItemDef> onTap;

  const _ShopSectionView({
    required this.items,
    required this.busyItemId,
    required this.canAct,
    required this.actionLabel,
    required this.priceIcon,
    required this.rewardLabels,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 620
            ? 2
            : 1;
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: 188,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return _ShopItemCard(
              item: item,
              enabled: canAct(item),
              busy: busyItemId == item.id,
              actionLabel: actionLabel(item),
              priceIcon: priceIcon(item),
              rewardLabels: rewardLabels(item),
              onTap: () => onTap(item),
            );
          },
        );
      },
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  final ShopItemDef item;
  final bool enabled;
  final bool busy;
  final String actionLabel;
  final IconData priceIcon;
  final List<String> rewardLabels;
  final VoidCallback onTap;

  const _ShopItemCard({
    required this.item,
    required this.enabled,
    required this.busy,
    required this.actionLabel,
    required this.priceIcon,
    required this.rewardLabels,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final inactive = !enabled && !busy;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF070A12).withValues(alpha: inactive ? 0.72 : 1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: inactive
              ? Colors.white.withValues(alpha: 0.12)
              : item.color.withValues(alpha: 0.58),
          width: inactive ? 1 : 1.5,
        ),
        boxShadow: inactive
            ? null
            : [
                BoxShadow(
                  color: item.color.withValues(alpha: 0.16),
                  blurRadius: 18,
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: inactive ? 0.08 : 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: item.color.withValues(alpha: 0.45)),
                ),
                child: Icon(
                  item.icon,
                  color: inactive ? Colors.white38 : item.color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.lt(item.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: inactive ? Colors.white54 : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.lt(item.subtitle),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        height: 1.22,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            height: 29,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: rewardLabels.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: item.color.withValues(alpha: 0.34),
                    ),
                  ),
                  child: Text(
                    rewardLabels[index],
                    style: TextStyle(
                      color: inactive ? Colors.white38 : item.color,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: FilledButton.icon(
              onPressed: enabled ? onTap : null,
              style: FilledButton.styleFrom(
                backgroundColor: item.color,
                disabledBackgroundColor: Colors.white10,
                foregroundColor: Colors.black,
                disabledForegroundColor: Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : Icon(priceIcon, size: 18),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopBackdrop extends StatelessWidget {
  const _ShopBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ShopBackdropPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _ShopBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.cyanAccent.withValues(alpha: 0.045)
      ..strokeWidth = 1;
    const step = 34.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final glowPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              Colors.purpleAccent.withValues(alpha: 0.16),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.15, size.height * 0.16),
              radius: size.width * 0.72,
            ),
          );
    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
