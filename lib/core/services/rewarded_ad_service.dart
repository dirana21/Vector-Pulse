import 'package:flutter/services.dart';

enum RewardedAdPlacement { revive, crystals }

class RewardedAdService {
  static const MethodChannel _channel = MethodChannel('vector_pulse/ads');
  static const String reviveAdUnitId = 'PUT_REVIVE_REWARDED_AD_UNIT_ID_HERE';
  static const String crystalRewardAdUnitId =
      'PUT_CRYSTAL_REWARDED_AD_UNIT_ID_HERE';

  
  
  static bool useMockAds = true;

  static Future<bool> showReviveAd() =>
      showRewardedAd(RewardedAdPlacement.revive);

  static Future<bool> showCrystalRewardAd() =>
      showRewardedAd(RewardedAdPlacement.crystals);

  static Future<bool> showRewardedAd(RewardedAdPlacement placement) async {
    if (useMockAds) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      return true;
    }

    try {
      final result = await _channel.invokeMethod<bool>('showRewardedAd', {
        'placement': placement.name,
        'adUnitId': placement == RewardedAdPlacement.revive
            ? reviveAdUnitId
            : crystalRewardAdUnitId,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}
