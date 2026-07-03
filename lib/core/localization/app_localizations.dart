import 'package:flutter/material.dart';
import 'package:vector_pulse/core/services/save_system.dart';

part 'app_localization_data.dart';

class AppLocalizations {
  static bool get isRussian => SaveSystem.languageCode == 'ru';
  static bool get isEnglish => SaveSystem.languageCode == 'en';

  static String tr(String key) {
    if (isRussian) return _ru[key] ?? key;
    return _en[key] ?? _ru[key] ?? key;
  }

  static String text(String value) {
    if (isRussian || value.trim().isEmpty) return value;
    final direct = _enText[value];
    if (direct != null) return direct;
    if (value.contains('\n')) {
      return value.split('\n').map(text).join('\n');
    }
    final weaponRequirement = RegExp(
      r'^Оружие ур\. (\d+) \+ (.+)$',
    ).firstMatch(value);
    if (weaponRequirement != null) {
      return 'Weapon lv. ${weaponRequirement.group(1)} + '
          '${text(weaponRequirement.group(2) ?? '')}';
    }
    final coreCode = RegExp(r'^КОД ЯДРА: (.+)$').firstMatch(value);
    if (coreCode != null) {
      return 'CORE CODE: ${coreCode.group(1)}';
    }
    final syncCode = RegExp(r'^СИНХРОНИЗАЦИЯ: (.+)$').firstMatch(value);
    if (syncCode != null) {
      return 'SYNCHRONIZE: ${syncCode.group(1)}';
    }
    if (_cyrillicPattern.hasMatch(value)) {
      return _fallbackEnglishText(value);
    }
    return value;
  }

  static String format(String key, Map<String, Object?> values) {
    var result = tr(key);
    for (final entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return result;
  }

  static String formatText(String source, Map<String, Object?> values) {
    var result = text(source);
    for (final entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return result;
  }
}

extension AppLocalizationContext on BuildContext {
  String tr(String key) => AppLocalizations.tr(key);
  String lt(String value) => AppLocalizations.text(value);
  String trf(String key, Map<String, Object?> values) =>
      AppLocalizations.format(key, values);
}

extension LocalizedString on String {
  String get loc => AppLocalizations.text(this);
}

final _cyrillicPattern = RegExp(r'[А-Яа-яЁё]');

String _fallbackEnglishText(String value) {
  final exact = _fallbackExactText[value];
  if (exact != null) return exact;

  final damage = RegExp(r'^Урон (.+) увеличен(?: на \d+%)?\.$').firstMatch(value);
  if (damage != null) {
    return '${_fallbackSubject(damage.group(1) ?? '')} damage increased.';
  }

  final radius = RegExp(r'^Радиус (.+) увеличен\.$').firstMatch(value);
  if (radius != null) {
    return '${_fallbackSubject(radius.group(1) ?? '')} radius increased.';
  }

  final speed = RegExp(r'^Скорость (.+) увеличена\.$').firstMatch(value);
  if (speed != null) {
    return '${_fallbackSubject(speed.group(1) ?? '')} speed increased.';
  }

  final cooldown = RegExp(r'^(.+) перезаряжаются быстрее\.$').firstMatch(value);
  if (cooldown != null) {
    return '${_fallbackSubject(cooldown.group(1) ?? '')} recharge faster.';
  }

  final firesMore = RegExp(r'^(.+) стреляет чаще\.$').firstMatch(value);
  if (firesMore != null) {
    return '${_fallbackSubject(firesMore.group(1) ?? '')} fires more often.';
  }

  final lastsLonger = RegExp(r'^(.+) живет дольше\.$').firstMatch(value);
  if (lastsLonger != null) {
    return '${_fallbackSubject(lastsLonger.group(1) ?? '')} lasts longer.';
  }

  var translated = value;
  for (final entry in _fallbackPhraseText.entries) {
    translated = translated.replaceAll(entry.key, entry.value);
  }
  if (!_cyrillicPattern.hasMatch(translated)) return translated;

  if (value == value.toUpperCase()) {
    return _fallbackTitle(value);
  }
  if (value.endsWith('.') || value.contains(' ')) {
    return 'Improves this talent with a permanent combat bonus.';
  }
  return 'Talent Upgrade';
}

String _fallbackTitle(String value) {
  var translated = value;
  for (final entry in _fallbackTitleText.entries) {
    translated = translated.replaceAll(entry.key, entry.value);
  }
  if (!_cyrillicPattern.hasMatch(translated)) return translated.toUpperCase();
  return 'TALENT UPGRADE';
}

String _fallbackSubject(String value) {
  var translated = value.toLowerCase();
  for (final entry in _fallbackSubjectText.entries) {
    translated = translated.replaceAll(entry.key, entry.value);
  }
  translated = translated.trim();
  if (translated.isEmpty || _cyrillicPattern.hasMatch(translated)) {
    return 'weapon';
  }
  return translated;
}
