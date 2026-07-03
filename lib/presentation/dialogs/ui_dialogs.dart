import 'package:flutter/material.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';

class UIDialogs {
  static Future<void> showMerchantShop(
    BuildContext context,
    GameEngine engine,
    VoidCallback onUpdate,
  ) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setShopState) {
            Widget buyBtn(
              String text,
              int goldCost,
              int crystalCost,
              VoidCallback onBuy,
            ) {
              bool canBuy =
                  engine.player.gold >= goldCost &&
                  engine.player.crystals >= crystalCost;
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: canBuy
                        ? Colors.amber.withValues(alpha: 0.2)
                        : Colors.grey.withValues(alpha: 0.2),
                    side: BorderSide(
                      color: canBuy ? Colors.amber : Colors.grey,
                    ),
                  ),
                  onPressed: canBuy
                      ? () {
                          setShopState(() {
                            engine.player.gold -= goldCost;
                            engine.player.crystals -= crystalCost;
                            onBuy();
                          });
                          onUpdate();
                        }
                      : null,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text,
                      style: TextStyle(
                        color: canBuy ? Colors.white : Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: Colors.black.withValues(alpha: 0.95),
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.amberAccent, width: 2),
                borderRadius: BorderRadius.circular(15),
              ),
              title: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.tr('void_merchant'),
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.trf('merchant_wallet', {
                        'gold': engine.player.gold,
                        'crystals': engine.player.crystals,
                      }),
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 20),
                  buyBtn(context.tr('repair'), 30, 0, () {
                    engine.player.health = engine.player.maxHealth;
                  }),
                  buyBtn(context.tr('titan_armor'), 100, 0, () {
                    engine.player.maxHealth += 50;
                    engine.player.health += 50;
                    engine.player.hasMaxHealthPassive = true;
                    engine.player.addPassiveLevel(UpgradeType.maxHealth);
                  }),
                  buyBtn(context.tr('core_booster'), 150, 0, () {
                    engine.player.damageMult += 0.2;
                    engine.player.hasDamageBoost = true;
                    engine.player.addPassiveLevel(UpgradeType.damageBoost);
                  }),
                  buyBtn(context.tr('super_booster'), 0, 1, () {
                    engine.player.damageMult += 0.5;
                    engine.player.hasDamageBoost = true;
                    engine.player.addPassiveLevel(UpgradeType.damageBoost);
                  }),
                  buyBtn(context.tr('merchant_exchange'), 0, 1, () {
                    engine.player.gold += 100;
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.tr('leave_shop'),
                      style: const TextStyle(
                        color: Colors.amberAccent,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
