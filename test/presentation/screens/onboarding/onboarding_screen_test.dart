import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/hive_keys.dart';
import 'package:koru/core/constants/koru_locale.dart';
import 'package:koru/data/models/profile_model.dart';
import 'package:koru/data/repositories/preset_repository.dart';
import 'package:koru/data/repositories/profile_repository.dart';
import 'package:koru/l10n/generated/app_localizations.dart';
import 'package:koru/platform/blocking_channel.dart';
import 'package:koru/platform/permission_channel.dart';
import 'package:koru/presentation/providers/app_list_provider.dart';
import 'package:koru/presentation/providers/locale_provider.dart';
import 'package:koru/presentation/providers/preset_provider.dart';
import 'package:koru/presentation/providers/profile_providers.dart';
import 'package:koru/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:koru/presentation/screens/onboarding/pages/presets_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../_helpers/l10n_test_utils.dart';
import '../../../_helpers/provider_test_utils.dart';

class _MockPresets extends Mock implements PresetRepository {}

class _MockProfiles extends Mock implements ProfileRepository {}

const _preset = KoruPreset(
  presetId: 1,
  title: 'Morning',
  emoji: '🌅',
  colorHex: '#8A6D52',
  dayFlags: 31,
  blockingMode: 0,
  typeCombinations: 1,
  intervals: [(fromMinutes: 420, toMinutes: 540)],
  blockedPackages: ['com.ig', 'com.missing'],
);

void main() {
  setUpAll(() => registerFallbackValue(_preset));

  late TestHarness h;
  late _MockPresets presets;

  void setUpHarness({required bool granted}) {
    presets = _MockPresets();
    h = buildTestContainer(
      extra: [
        presetRepositoryProvider.overrideWithValue(presets),
        profileRepositoryProvider.overrideWithValue(_MockProfiles()),
        allPresetsProvider.overrideWith((ref) async => [_preset]),
        profilesProvider.overrideWith((ref) => Stream.value(<ProfileModel>[])),
        installedAppsProvider.overrideWith(
          (ref) async => [
            InstalledAppInfo(packageName: 'com.ig', label: 'Instagram'),
          ],
        ),
      ],
    );
    addTearDown(h.dispose);
    when(
      () => h.hive.getString(any(), any()),
    ).thenReturn(KoruLocale.system.storageValue);
    when(() => h.hive.put(any(), any(), any())).thenAnswer((_) async {});
    when(h.permission.checkAllPermissions).thenAnswer(
      (_) async => KoruPermissionStatus.fromMap({
        'accessibility': granted,
        'usageStats': true,
        'overlay': true,
      }),
    );
  }

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: h.container,
        child: Consumer(
          builder: (_, ref, _) => MaterialApp(
            locale: ref.watch(localePreferenceProvider) == KoruLocale.italian
                ? const Locale('it')
                : const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('avvisa se manca un permesso obbligatorio, senza trattenere', (
    tester,
  ) async {
    setUpHarness(granted: false);
    await pump(tester, const OnboardingScreen());
    await tap(tester, enL10n.commonContinue);
    expect(find.text(enL10n.permissionsTitle), findsOneWidget);

    await tap(tester, enL10n.commonContinue);
    expect(find.text(enL10n.onboardingMissingTitle), findsOneWidget);
    await tap(tester, enL10n.onboardingMissingStay);
    expect(find.text(enL10n.permissionsTitle), findsOneWidget);

    await tap(tester, enL10n.commonContinue);
    await tap(tester, enL10n.onboardingMissingContinue);
    expect(find.text(enL10n.onboardingPresetsTitle), findsOneWidget);
  });

  testWidgets('saltare senza permessi avvisa, e riporta lì', (tester) async {
    setUpHarness(granted: false);
    await pump(tester, const OnboardingScreen());
    await tap(tester, enL10n.onboardingSkipForNow);
    await tap(tester, enL10n.onboardingMissingStay);
    expect(find.text(enL10n.permissionsTitle), findsOneWidget);
    verifyNever(
      () => h.hive.put(any(), HiveKeys.isOnboardingPassed, any()),
    );
  });

  testWidgets('con i permessi a posto non chiede nulla, e il back torna indietro', (
    tester,
  ) async {
    setUpHarness(granted: true);
    await pump(tester, const OnboardingScreen());
    await tap(tester, enL10n.commonContinue);
    await tap(tester, enL10n.commonContinue);
    expect(find.text(enL10n.onboardingPresetsTitle), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(enL10n.permissionsTitle), findsOneWidget);
  });

  testWidgets('la lingua si cambia dalla prima pagina', (tester) async {
    setUpHarness(granted: true);
    await pump(tester, const OnboardingScreen());
    await tap(tester, 'Italiano');
    expect(find.text('Continua'), findsOneWidget);
    verify(() => h.profileCh.setAppLocale('it')).called(1);
  });

  group('preset', () {
    testWidgets('nomina solo le app installate, e accende il profilo', (
      tester,
    ) async {
      setUpHarness(granted: true);
      when(
        () => presets.apply(any(), title: any(named: 'title')),
      ).thenAnswer((_) async => 1);
      await pump(tester, const Scaffold(body: PresetsPage()));

      expect(find.textContaining('07:00–09:00'), findsOneWidget);
      expect(find.textContaining('Instagram'), findsOneWidget);
      expect(find.textContaining('com.missing'), findsNothing);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      verify(
        () => presets.apply(_preset, title: enL10n.presetMindfulMorning),
      ).called(1);
    });

    testWidgets('se la creazione fallisce lo dice e resta spento', (
      tester,
    ) async {
      setUpHarness(granted: true);
      when(
        () => presets.apply(any(), title: any(named: 'title')),
      ).thenThrow(StateError('db'));
      await pump(tester, const Scaffold(body: PresetsPage()));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text(enL10n.onboardingPresetError), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    });
  });
}
