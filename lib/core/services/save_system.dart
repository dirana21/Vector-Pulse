import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vector_pulse/domain/models/global_talent.dart';

class SaveSystem {
  static const String _secureSaveKey = 'vp_secure_save_v1';
  static const String _secureInstallKey = 'vp_secure_install_key';
  static const String _securePepper = 'vector_pulse_local_save_guard';
  static const String _defaultHeroName =
      '\u0410\u0412\u0410\u041d\u0413\u0410\u0420\u0414';
  static const String _legacyPulsarName =
      '\u041f\u0423\u041b\u042c\u0421\u0410\u0420';
  static const String _vectorHeroName =
      '\u0412\u0415\u041a\u0422\u041e\u0420';
  static const int _mask32 = 0xFFFFFFFF;

  static int globalGold = 0;
  static int globalCrystals = 0;
  static List<String> unlockedCharacters = [_defaultHeroName];
  static List<String> discoveredSynergies = [];
  static String selectedCharacterName = _defaultHeroName;
  static List<int> unlockedMapIds = [1];
  static int selectedMapId = 1;
  static Map<String, int> heroMasteryXp = {};
  static Map<String, Set<String>> heroTalents = {};
  static Map<String, int> globalTalents = {};
  static Set<String> purchasedShopItems = {};
  static Set<String> ownedSkinIds = {};
  static Map<String, String> equippedSkinByHero = {};
  static int heroTickets = 0;
  static int goldBoostRuns = 0;
  static int masteryBoostRuns = 0;
  static String lastDailyGiftDay = '';
  static String languageCode = 'ru';
  static final ValueNotifier<String> languageNotifier =
      ValueNotifier<String>('ru');

  static const List<int> masteryLevelThresholds = [
    0,
    250,
    600,
    1050,
    1600,
    2250,
    3000,
    3900,
    4950,
    6150,
    7500,
    9000,
    10650,
    12450,
    14400,
    16500,
    18750,
    21150,
    23700,
    26400,
    29250,
    32250,
    35400,
    38700,
    42150,
  ];

  static int get maxMasteryLevel => masteryLevelThresholds.length;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _resetToDefaults();
    final loadedSecure = _loadSecureSave(prefs);
    if (!loadedSecure) {
      _loadLegacySave(prefs);
    }

    var changed = false;
    if (unlockedCharacters.remove(_legacyPulsarName) &&
        !unlockedCharacters.contains(_vectorHeroName)) {
      unlockedCharacters.add(_vectorHeroName);
      changed = true;
    }
    if (selectedCharacterName == _legacyPulsarName) {
      selectedCharacterName = _vectorHeroName;
      changed = true;
    }

    if (!loadedSecure || changed) {
      await _persistSecure(prefs);
      await _clearLegacySave(prefs);
    }
  }

  static Future<void> saveLoot(
    int gold,
    int crystals, {
    Iterable<String> synergies = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    var earnedGold = gold;
    if (earnedGold > 0 && goldBoostRuns > 0) {
      earnedGold *= 2;
      goldBoostRuns -= 1;
    }
    globalGold += earnedGold;
    globalCrystals += crystals;
    discoveredSynergies = {...discoveredSynergies, ...synergies}.toList();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
  }

  static Future<void> addCrystals(int amount) async {
    if (amount <= 0) return;
    await grantShopReward(crystals: amount);
  }

  static Future<void> addGold(int amount) async {
    if (amount <= 0) return;
    await grantShopReward(gold: amount);
  }

  static Future<void> setLanguage(String code) async {
    final normalized = code == 'en' ? 'en' : 'ru';
    if (languageCode == normalized) return;
    languageCode = normalized;
    languageNotifier.value = normalized;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
  }

  static Future<void> grantShopReward({
    int gold = 0,
    int crystals = 0,
    int heroTicketCount = 0,
    int goldBoostRunCount = 0,
    int masteryBoostRunCount = 0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    var changed = false;
    if (gold > 0) {
      globalGold += gold;
      changed = true;
    }
    if (crystals > 0) {
      globalCrystals += crystals;
      changed = true;
    }
    if (heroTicketCount > 0) {
      heroTickets += heroTicketCount;
      changed = true;
    }
    if (goldBoostRunCount > 0) {
      goldBoostRuns += goldBoostRunCount;
      changed = true;
    }
    if (masteryBoostRunCount > 0) {
      masteryBoostRuns += masteryBoostRunCount;
      changed = true;
    }
    if (changed) {
      await _persistSecure(prefs);
      await _clearLegacySave(prefs);
    }
  }

  static Future<bool> spendGold(int amount) async {
    if (amount <= 0) return true;
    if (globalGold < amount) return false;
    globalGold -= amount;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static Future<bool> spendCrystals(int amount) async {
    if (amount <= 0) return true;
    if (globalCrystals < amount) return false;
    globalCrystals -= amount;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static bool get canClaimDailyGift => lastDailyGiftDay != _todayKey();

  static Future<bool> claimDailyGift({int gold = 300, int crystals = 2}) async {
    final today = _todayKey();
    if (lastDailyGiftDay == today) return false;
    lastDailyGiftDay = today;
    await grantShopReward(gold: gold, crystals: crystals);
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static String _todayKey() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  static Future<void> saveSelectedCharacter(String name) async {
    selectedCharacterName = name;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
  }

  static Future<void> saveSelectedMap(int mapId) async {
    if (!unlockedMapIds.contains(mapId)) return;
    selectedMapId = mapId;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
  }

  static Future<bool> completeMap(int mapId) async {
    final nextMapId = mapId + 1;
    if (nextMapId > 10 || unlockedMapIds.contains(nextMapId)) return false;
    unlockedMapIds.add(nextMapId);
    unlockedMapIds.sort();
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static int masteryXpForHero(String heroKey) => heroMasteryXp[heroKey] ?? 0;

  static int masteryLevelForXp(int xp) {
    var level = 1;
    for (var i = 1; i < masteryLevelThresholds.length; i++) {
      if (xp < masteryLevelThresholds[i]) break;
      level = i + 1;
    }
    return level;
  }

  static int masteryLevelForHero(String heroKey) =>
      masteryLevelForXp(masteryXpForHero(heroKey));

  static int masteryPointsEarned(String heroKey) {
    final level = masteryLevelForHero(heroKey);
    if (level < 1) return 1;
    if (level > 25) return 25;
    return level;
  }

  static int spentTalentPoints(String heroKey) =>
      heroTalents[heroKey]?.length ?? 0;

  static int availableTalentPoints(String heroKey) {
    final points = masteryPointsEarned(heroKey) - spentTalentPoints(heroKey);
    return points < 0 ? 0 : points;
  }

  static bool hasHeroTalent(String heroKey, String nodeId) =>
      heroTalents[heroKey]?.contains(nodeId) ?? false;

  static Future<int> addHeroMasteryXp(String heroKey, int amount) async {
    if (amount <= 0) return masteryLevelForHero(heroKey);
    var earnedXp = amount;
    final prefs = await SharedPreferences.getInstance();
    if (masteryBoostRuns > 0) {
      earnedXp *= 2;
      masteryBoostRuns -= 1;
    }
    heroMasteryXp[heroKey] = masteryXpForHero(heroKey) + earnedXp;
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return masteryLevelForHero(heroKey);
  }

  static Future<bool> purchaseHeroTalent(
    String heroKey,
    String nodeId, {
    String? prerequisite,
  }) async {
    if (hasHeroTalent(heroKey, nodeId) ||
        availableTalentPoints(heroKey) <= 0 ||
        (prerequisite != null && !hasHeroTalent(heroKey, prerequisite))) {
      return false;
    }
    heroTalents.putIfAbsent(heroKey, () => <String>{}).add(nodeId);
    await _saveHeroTalents();
    return true;
  }

  static Future<bool> resetHeroTalentBranch(
    String heroKey,
    Iterable<String> nodeIds,
  ) async {
    final owned = heroTalents[heroKey];
    if (owned == null || owned.isEmpty) return false;
    final before = owned.length;
    owned.removeAll(nodeIds);
    if (owned.isEmpty) heroTalents.remove(heroKey);
    if (before == (heroTalents[heroKey]?.length ?? 0)) return false;
    await _saveHeroTalents();
    return true;
  }

  static Future<void> _saveHeroTalents() async {
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
  }

  static int globalTalentLevel(String id) => globalTalents[id] ?? 0;

  static int get globalTalentTotalLevel =>
      globalTalents.values.fold(0, (sum, level) => sum + level);

  static bool isGlobalTalentMaxed(GlobalTalentDef talent) =>
      globalTalentLevel(talent.id) >= talent.maxLevel;

  static bool isGlobalTalentUnlocked(GlobalTalentDef talent) =>
      talent.prerequisiteId == null ||
      globalTalentLevel(talent.prerequisiteId!) > 0;

  static bool canPurchaseGlobalTalent(GlobalTalentDef talent) {
    final currentLevel = globalTalentLevel(talent.id);
    return currentLevel < talent.maxLevel &&
        isGlobalTalentUnlocked(talent) &&
        globalGold >= talent.goldCostForLevel(currentLevel);
  }

  static int globalTalentGoldCost(GlobalTalentDef talent) =>
      talent.goldCostForLevel(globalTalentLevel(talent.id));

  static Future<bool> purchaseGlobalTalent(GlobalTalentDef talent) async {
    final currentLevel = globalTalentLevel(talent.id);
    if (currentLevel >= talent.maxLevel) return false;
    if (!isGlobalTalentUnlocked(talent)) return false;
    final goldCost = talent.goldCostForLevel(currentLevel);
    if (globalGold < goldCost) return false;

    globalGold -= goldCost;
    globalTalents[talent.id] = currentLevel + 1;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static double _globalTalentValue(GlobalTalentStat stat) =>
      globalTalentDatabase
          .where((talent) => talent.stat == stat)
          .fold<double>(
            0,
            (sum, talent) =>
                sum + globalTalentLevel(talent.id) * talent.valuePerLevel,
          );

  static double _globalTalentPercent(GlobalTalentStat stat) =>
      _globalTalentValue(stat) / 100.0;

  static double get globalDamageMultiplier =>
      1.0 + _globalTalentPercent(GlobalTalentStat.damage);

  static double get globalExperienceMultiplier =>
      1.0 + _globalTalentPercent(GlobalTalentStat.experience);

  static double get globalMagnetBonus =>
      _globalTalentValue(GlobalTalentStat.magnet);

  static double get globalPowerUpMultiplier =>
      1.0 + _globalTalentPercent(GlobalTalentStat.powerUps);

  static double get globalEnemyDensityMultiplier =>
      1.0 + _globalTalentPercent(GlobalTalentStat.enemyDensity);

  static double get globalGoldMultiplier =>
      1.0 + _globalTalentPercent(GlobalTalentStat.gold);

  static Future<bool> exchangeCrystalForGold([int amount = 1]) async {
    if (amount <= 0) return false;
    if (globalCrystals < amount) return false;
    globalCrystals -= amount;
    globalGold += amount * 100;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static Future<bool> buyCharacter(String name, int price) async {
    if (unlockedCharacters.contains(name)) return false;
    final paid = await spendGold(price);
    if (!paid) return false;
    await unlockCharacter(name);
    return true;
  }

  static Future<bool> unlockCharacter(String name) async {
    if (unlockedCharacters.contains(name)) return false;
    unlockedCharacters.add(name);
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static Future<bool> spendHeroTicket() async {
    if (heroTickets <= 0) return false;
    heroTickets -= 1;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static bool hasPurchasedShopItem(String id) =>
      purchasedShopItems.contains(id);

  static Future<void> markShopItemPurchased(String id) async {
    if (purchasedShopItems.add(id)) {
      final prefs = await SharedPreferences.getInstance();
      await _persistSecure(prefs);
      await _clearLegacySave(prefs);
    }
  }

  static bool ownsSkin(String skinId) => ownedSkinIds.contains(skinId);

  static Future<bool> unlockSkin(String skinId) async {
    if (!ownedSkinIds.add(skinId)) return false;
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
    return true;
  }

  static String? equippedSkinForHero(String heroName) =>
      equippedSkinByHero[heroName];

  static bool isSkinEquipped(String heroName, String skinId) =>
      equippedSkinByHero[heroName] == skinId;

  static bool isDefaultSkinEquipped(String heroName) =>
      !equippedSkinByHero.containsKey(heroName);

  static Future<bool> buySkin(
    String heroName,
    String skinId,
    int priceCrystals,
  ) async {
    if (ownedSkinIds.contains(skinId)) {
      return equipSkin(heroName, skinId);
    }
    final paid = await spendCrystals(priceCrystals);
    if (!paid) return false;
    await unlockSkin(skinId);
    return equipSkin(heroName, skinId);
  }

  static Future<bool> equipSkin(String heroName, String skinId) async {
    if (!ownedSkinIds.contains(skinId)) return false;
    equippedSkinByHero[heroName] = skinId;
    await _saveEquippedSkins();
    return true;
  }

  static Future<bool> unequipSkin(String heroName) async {
    if (!equippedSkinByHero.containsKey(heroName)) return false;
    equippedSkinByHero.remove(heroName);
    await _saveEquippedSkins();
    return true;
  }

  static Future<void> _saveEquippedSkins() async {
    final prefs = await SharedPreferences.getInstance();
    await _persistSecure(prefs);
    await _clearLegacySave(prefs);
  }

  static void _resetToDefaults() {
    globalGold = 0;
    globalCrystals = 0;
    unlockedCharacters = [_defaultHeroName];
    discoveredSynergies = [];
    selectedCharacterName = _defaultHeroName;
    unlockedMapIds = [1];
    selectedMapId = 1;
    heroMasteryXp = {};
    heroTalents = {};
    globalTalents = {};
    purchasedShopItems = {};
    ownedSkinIds = {};
    equippedSkinByHero = {};
    heroTickets = 0;
    goldBoostRuns = 0;
    masteryBoostRuns = 0;
    lastDailyGiftDay = '';
    languageCode = 'ru';
    languageNotifier.value = languageCode;
  }

  static void _loadLegacySave(SharedPreferences prefs) {
    globalGold = prefs.getInt('globalGold') ?? 0;
    globalCrystals = prefs.getInt('globalCrystals') ?? 0;
    unlockedCharacters =
        prefs.getStringList('unlockedCharacters') ?? [_defaultHeroName];
    if (unlockedCharacters.isEmpty) unlockedCharacters = [_defaultHeroName];
    discoveredSynergies = prefs.getStringList('discoveredSynergies') ?? [];
    selectedCharacterName =
        prefs.getString('selectedCharacterName') ?? _defaultHeroName;
    unlockedMapIds =
        (prefs.getStringList('unlockedMapIds') ?? ['1'])
            .map(int.tryParse)
            .whereType<int>()
            .toSet()
            .toList()
          ..sort();
    if (unlockedMapIds.isEmpty) unlockedMapIds = [1];
    selectedMapId = prefs.getInt('selectedMapId') ?? 1;
    if (!unlockedMapIds.contains(selectedMapId)) selectedMapId = 1;

    heroMasteryXp = {};
    for (final entry in prefs.getStringList('heroMasteryXp') ?? const []) {
      final separator = entry.lastIndexOf('|');
      if (separator <= 0) continue;
      final value = int.tryParse(entry.substring(separator + 1));
      if (value != null) {
        heroMasteryXp[entry.substring(0, separator)] = value;
      }
    }

    heroTalents = {};
    for (final entry in prefs.getStringList('heroTalents') ?? const []) {
      final separator = entry.indexOf('|');
      if (separator <= 0 || separator >= entry.length - 1) continue;
      final heroKey = entry.substring(0, separator);
      final nodeId = entry.substring(separator + 1);
      heroTalents.putIfAbsent(heroKey, () => <String>{}).add(nodeId);
    }

    globalTalents = {};
    for (final entry in prefs.getStringList('globalTalents') ?? const []) {
      final separator = entry.indexOf('|');
      if (separator <= 0 || separator >= entry.length - 1) continue;
      final value = int.tryParse(entry.substring(separator + 1));
      if (value != null && value > 0) {
        globalTalents[entry.substring(0, separator)] = value;
      }
    }

    purchasedShopItems = (prefs.getStringList('purchasedShopItems') ?? const [])
        .toSet();
    ownedSkinIds = (prefs.getStringList('ownedSkinIds') ?? const []).toSet();
    equippedSkinByHero = {};
    for (final entry in prefs.getStringList('equippedSkinByHero') ?? const []) {
      final separator = entry.indexOf('|');
      if (separator <= 0 || separator >= entry.length - 1) continue;
      equippedSkinByHero[entry.substring(0, separator)] = entry.substring(
        separator + 1,
      );
    }
    heroTickets = prefs.getInt('heroTickets') ?? 0;
    goldBoostRuns = prefs.getInt('goldBoostRuns') ?? 0;
    masteryBoostRuns = prefs.getInt('masteryBoostRuns') ?? 0;
    lastDailyGiftDay = prefs.getString('lastDailyGiftDay') ?? '';
    languageCode = prefs.getString('languageCode') == 'en' ? 'en' : 'ru';
    languageNotifier.value = languageCode;
  }

  static bool _loadSecureSave(SharedPreferences prefs) {
    final packed = prefs.getString(_secureSaveKey);
    final secret = prefs.getString(_secureInstallKey);
    if (packed == null || secret == null || secret.isEmpty) return false;

    try {
      final envelopeText = utf8.decode(
        base64Url.decode(base64Url.normalize(packed)),
      );
      final envelope = jsonDecode(envelopeText);
      if (envelope is! Map<String, dynamic> || envelope['v'] != 1) {
        return false;
      }

      final nonce = envelope['n'];
      final cipherText = envelope['d'];
      final tag = envelope['t'];
      if (nonce is! String || cipherText is! String || tag is! String) {
        return false;
      }

      final cipher = base64Url.decode(base64Url.normalize(cipherText));
      if (_secureTag(secret, nonce, cipher) != tag) return false;

      final plain = _xorWithKeyStream(cipher, _keyMaterial(secret, nonce));
      final data = jsonDecode(utf8.decode(plain));
      if (data is! Map<String, dynamic>) return false;
      _applySecureSave(data);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _persistSecure([SharedPreferences? existingPrefs]) async {
    final prefs = existingPrefs ?? await SharedPreferences.getInstance();
    final secret = await _installSecret(prefs);
    final nonce = base64Url.encode(_randomBytes(12));
    final plain = utf8.encode(jsonEncode(_securePayload()));
    final cipher = _xorWithKeyStream(plain, _keyMaterial(secret, nonce));
    final envelope = {
      'v': 1,
      'n': nonce,
      'd': base64Url.encode(cipher),
      't': _secureTag(secret, nonce, cipher),
    };
    final packed = base64Url.encode(utf8.encode(jsonEncode(envelope)));
    await prefs.setString(_secureSaveKey, packed);
  }

  static Future<String> _installSecret(SharedPreferences prefs) async {
    final existing = prefs.getString(_secureInstallKey);
    if (existing != null && existing.length >= 24) return existing;

    final secret = base64Url.encode(_randomBytes(32));
    await prefs.setString(_secureInstallKey, secret);
    return secret;
  }

  static Map<String, Object?> _securePayload() {
    return {
      'globalGold': globalGold,
      'globalCrystals': globalCrystals,
      'unlockedCharacters': unlockedCharacters,
      'discoveredSynergies': discoveredSynergies,
      'selectedCharacterName': selectedCharacterName,
      'unlockedMapIds': unlockedMapIds,
      'selectedMapId': selectedMapId,
      'heroMasteryXp': heroMasteryXp,
      'heroTalents': heroTalents.map(
        (key, value) => MapEntry(key, value.toList()..sort()),
      ),
      'globalTalents': globalTalents,
      'purchasedShopItems': purchasedShopItems.toList()..sort(),
      'ownedSkinIds': ownedSkinIds.toList()..sort(),
      'equippedSkinByHero': equippedSkinByHero,
      'heroTickets': heroTickets,
      'goldBoostRuns': goldBoostRuns,
      'masteryBoostRuns': masteryBoostRuns,
      'lastDailyGiftDay': lastDailyGiftDay,
      'languageCode': languageCode,
    };
  }

  static void _applySecureSave(Map<String, dynamic> data) {
    globalGold = _readInt(data['globalGold']);
    globalCrystals = _readInt(data['globalCrystals']);
    unlockedCharacters = _readStringList(
      data['unlockedCharacters'],
      fallback: [_defaultHeroName],
    );
    if (unlockedCharacters.isEmpty) unlockedCharacters = [_defaultHeroName];
    discoveredSynergies = _readStringList(data['discoveredSynergies']);
    selectedCharacterName = _readString(
      data['selectedCharacterName'],
      fallback: _defaultHeroName,
    );
    unlockedMapIds = _readIntList(data['unlockedMapIds'], fallback: [1]);
    if (unlockedMapIds.isEmpty) unlockedMapIds = [1];
    selectedMapId = _readInt(data['selectedMapId'], fallback: 1);
    if (!unlockedMapIds.contains(selectedMapId)) selectedMapId = 1;
    heroMasteryXp = _readIntMap(data['heroMasteryXp']);
    heroTalents = _readStringSetMap(data['heroTalents']);
    globalTalents = _readIntMap(data['globalTalents']);
    purchasedShopItems = _readStringSet(data['purchasedShopItems']);
    ownedSkinIds = _readStringSet(data['ownedSkinIds']);
    equippedSkinByHero = _readStringMap(data['equippedSkinByHero']);
    heroTickets = _readInt(data['heroTickets']);
    goldBoostRuns = _readInt(data['goldBoostRuns']);
    masteryBoostRuns = _readInt(data['masteryBoostRuns']);
    lastDailyGiftDay = _readString(data['lastDailyGiftDay']);
    languageCode = _readString(data['languageCode'], fallback: 'ru') == 'en'
        ? 'en'
        : 'ru';
    languageNotifier.value = languageCode;
  }

  static String _readString(Object? value, {String fallback = ''}) =>
      value is String ? value : fallback;

  static int _readInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }

  static List<String> _readStringList(
    Object? value, {
    List<String> fallback = const [],
  }) {
    if (value is! List) return [...fallback];
    return value.whereType<String>().toList();
  }

  static List<int> _readIntList(
    Object? value, {
    List<int> fallback = const [],
  }) {
    if (value is! List) return [...fallback];
    return value
        .map((item) => _readInt(item, fallback: -1))
        .where((id) => id >= 0)
        .toList();
  }

  static Set<String> _readStringSet(Object? value) =>
      _readStringList(value).toSet();

  static Map<String, String> _readStringMap(Object? value) {
    final result = <String, String>{};
    if (value is! Map) return result;
    for (final entry in value.entries) {
      if (entry.key is String && entry.value is String) {
        result[entry.key as String] = entry.value as String;
      }
    }
    return result;
  }

  static Map<String, int> _readIntMap(Object? value) {
    final result = <String, int>{};
    if (value is! Map) return result;
    for (final entry in value.entries) {
      if (entry.key is String) {
        result[entry.key as String] = _readInt(entry.value);
      }
    }
    return result;
  }

  static Map<String, Set<String>> _readStringSetMap(Object? value) {
    final result = <String, Set<String>>{};
    if (value is! Map) return result;
    for (final entry in value.entries) {
      if (entry.key is String) {
        result[entry.key as String] = _readStringSet(entry.value);
      }
    }
    return result;
  }

  static List<int> _keyMaterial(String secret, String nonce) =>
      utf8.encode('$_securePepper|$secret|$nonce');

  static List<int> _xorWithKeyStream(List<int> input, List<int> keyMaterial) {
    var state = _hash32(keyMaterial);
    if (state == 0) state = 0x9E3779B9;
    var word = 0;
    final output = List<int>.filled(input.length, 0);

    for (var i = 0; i < input.length; i++) {
      if (i % 4 == 0) {
        state = _nextXorShift32(state);
        word = state;
      }
      output[i] = input[i] ^ ((word >> ((i % 4) * 8)) & 0xFF);
    }
    return output;
  }

  static int _nextXorShift32(int value) {
    value &= _mask32;
    value ^= (value << 13) & _mask32;
    value ^= value >> 17;
    value ^= (value << 5) & _mask32;
    return value & _mask32;
  }

  static String _secureTag(String secret, String nonce, List<int> cipher) {
    final bytes = [
      ...utf8.encode('tag|$_securePepper|$secret|$nonce'),
      ...cipher,
    ];
    return _hash32(bytes).toRadixString(16).padLeft(8, '0');
  }

  static int _hash32(List<int> bytes) {
    var hash = 0x811C9DC5;
    for (final byte in bytes) {
      hash ^= byte & 0xFF;
      hash = (hash * 0x01000193) & _mask32;
    }
    return hash & _mask32;
  }

  static List<int> _randomBytes(int length) {
    Random random;
    try {
      random = Random.secure();
    } catch (_) {
      random = Random(DateTime.now().microsecondsSinceEpoch);
    }
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  static Future<void> _clearLegacySave(SharedPreferences prefs) async {
    const keys = [
      'globalGold',
      'globalCrystals',
      'unlockedCharacters',
      'discoveredSynergies',
      'selectedCharacterName',
      'unlockedMapIds',
      'selectedMapId',
      'heroMasteryXp',
      'heroTalents',
      'globalTalents',
      'purchasedShopItems',
      'ownedSkinIds',
      'equippedSkinByHero',
      'heroTickets',
      'goldBoostRuns',
      'masteryBoostRuns',
      'lastDailyGiftDay',
      'languageCode',
    ];

    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}
