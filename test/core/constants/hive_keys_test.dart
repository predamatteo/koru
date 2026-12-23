import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/hive_keys.dart';

void main() {
  group('HiveKeys box names', () {
    final boxNames = <String>{
      HiveKeys.settingsBox,
      HiveKeys.onboardingBox,
      HiveKeys.uiStateBox,
      HiveKeys.cacheBox,
      HiveKeys.hiddenAppsBox,
    };

    test('there are exactly 5 unique box names', () {
      expect(boxNames.length, 5);
    });

    test('all box names start with "koru_" prefix', () {
      for (final name in boxNames) {
        expect(
          name.startsWith('koru_'),
          isTrue,
          reason: 'Box "$name" missing koru_ prefix',
        );
      }
    });

    test('exposes the documented literal values', () {
      expect(HiveKeys.settingsBox, 'koru_settings');
      expect(HiveKeys.onboardingBox, 'koru_onboarding');
      expect(HiveKeys.uiStateBox, 'koru_ui_state');
      expect(HiveKeys.cacheBox, 'koru_cache');
      expect(HiveKeys.hiddenAppsBox, 'koru_hidden_apps');
    });
  });

  group('HiveKeys settings-box keys', () {
    final settingsKeys = <String>{
      HiveKeys.strictModeEnabled,
      HiveKeys.monochromeEnabled,
      HiveKeys.localeCode,
    };

    test('all settings keys are unique', () {
      // The Set literal above would dedupe; assert the size matches the
      // expected count to defend against future duplicates.
      expect(settingsKeys.length, 3);
    });

    test('STRICT_MODE_ENABLED, MONOCHROME_ENABLED literals', () {
      expect(HiveKeys.strictModeEnabled, 'STRICT_MODE_ENABLED');
      expect(HiveKeys.monochromeEnabled, 'MONOCHROME_ENABLED');
    });

    test('every settings key matches SCREAMING_SNAKE_CASE', () {
      final pattern = RegExp(r'^[A-Z][A-Z0-9_]*$');
      for (final key in settingsKeys) {
        expect(
          pattern.hasMatch(key),
          isTrue,
          reason: 'Settings key "$key" is not SCREAMING_SNAKE_CASE',
        );
      }
    });
  });

  group('HiveKeys keys across all boxes', () {
    final allKeys = <String>{
      // settings
      HiveKeys.strictModeEnabled,
      HiveKeys.monochromeEnabled,
      HiveKeys.localeCode,
      // onboarding
      HiveKeys.isOnboardingPassed,
      // ui_state
      HiveKeys.activeFontId,
      HiveKeys.launcherLeftShortcut,
      HiveKeys.launcherRightShortcut,
      // hidden apps
      HiveKeys.hiddenApps,
      HiveKeys.renamedApps,
    };

    test('every key is non-empty', () {
      for (final key in allKeys) {
        expect(key, isNotEmpty);
      }
    });

    test('every key follows SCREAMING_SNAKE_CASE', () {
      final pattern = RegExp(r'^[A-Z][A-Z0-9_]*$');
      for (final key in allKeys) {
        expect(
          pattern.hasMatch(key),
          isTrue,
          reason: 'Key "$key" is not SCREAMING_SNAKE_CASE',
        );
      }
    });

    test('keys do not collide with box names', () {
      final boxNames = <String>{
        HiveKeys.settingsBox,
        HiveKeys.onboardingBox,
        HiveKeys.uiStateBox,
        HiveKeys.cacheBox,
        HiveKeys.hiddenAppsBox,
      };
      expect(allKeys.intersection(boxNames), isEmpty);
    });
  });
}
