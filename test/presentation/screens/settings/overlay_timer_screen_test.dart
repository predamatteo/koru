import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/hive_keys.dart';
import 'package:koru/l10n/generated/app_localizations.dart';
import 'package:koru/presentation/providers/overlay_countdown_provider.dart';
import 'package:koru/presentation/screens/settings/sub_screens/overlay_timer_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../../_helpers/l10n_test_utils.dart';
import '../../../_helpers/provider_test_utils.dart';

TestHarness _harness({int stored = kOverlayCountdownDefaultSeconds}) {
  final h = buildTestContainer();
  when(
    () => h.hive.getInt(
      HiveKeys.settingsBox,
      HiveKeys.overlayCountdownSeconds,
      defaultValue: any(named: 'defaultValue'),
    ),
  ).thenReturn(stored);
  when(() => h.hive.put(any(), any(), any())).thenAnswer((_) async {});
  // `unlockChallengeLevelProvider` legge il livello da Hive.
  when(() => h.hive.get<String>(any(), any())).thenReturn(null);
  return h;
}

Widget _wrap(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const OverlayTimerScreen(),
  ),
);

/// Muove lo slider chiamandone i callback: un `drag` su un Slider dipende da
/// larghezza e densità del renderer di test e non dice nulla in più.
Future<void> _moveSliderTo(WidgetTester tester, int seconds) async {
  final slider = tester.widget<Slider>(find.byType(Slider));
  slider.onChanged!(seconds.toDouble());
  await tester.pumpAndSettle();
  slider.onChangeEnd!(seconds.toDouble());
  await tester.pumpAndSettle();
}

void main() {
  group('OverlayTimerScreen', () {
    testWidgets('shows the persisted value', (tester) async {
      final h = _harness(stored: 20);
      addTearDown(h.dispose);

      await tester.pumpWidget(_wrap(h.container));
      await tester.pumpAndSettle();

      expect(find.text(enL10n.overlayTimerHeadline(20)), findsOneWidget);
      expect(tester.widget<Slider>(find.byType(Slider)).value, 20.0);
    });

    testWidgets('the slider cannot go below the minimum', (tester) async {
      final h = _harness();
      addTearDown(h.dispose);

      await tester.pumpWidget(_wrap(h.container));
      await tester.pumpAndSettle();

      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.min, kOverlayCountdownMinSeconds.toDouble());
      expect(slider.max, kOverlayCountdownMaxSeconds.toDouble());
    });

    testWidgets('raising the countdown is free — no challenge', (tester) async {
      // Solo la direzione che INDEBOLISCE è gateata: aggiungere attrito deve
      // restare a costo zero, come per profili, siti e limiti.
      final h = _harness(stored: 8);
      addTearDown(h.dispose);

      await tester.pumpWidget(_wrap(h.container));
      await tester.pumpAndSettle();
      await _moveSliderTo(tester, 30);

      expect(find.text(enL10n.challengeIntroTitle), findsNothing);
      verify(
        () => h.hive.put(
          HiveKeys.settingsBox,
          HiveKeys.overlayCountdownSeconds,
          30,
        ),
      ).called(1);
      verify(() => h.profileCh.setOverlayCountdownSeconds(30)).called(1);
    });

    testWidgets('shortening the countdown asks for the challenge', (
      tester,
    ) async {
      final h = _harness(stored: 40);
      addTearDown(h.dispose);

      await tester.pumpWidget(_wrap(h.container));
      await tester.pumpAndSettle();
      await _moveSliderTo(tester, 10);

      expect(find.text(enL10n.challengeIntroTitle), findsOneWidget);
      // Niente è stato salvato: la sfida non è ancora stata superata.
      verifyNever(() => h.hive.put(any(), any(), any()));
      verifyNever(() => h.profileCh.setOverlayCountdownSeconds(any()));
    });

    testWidgets('a refused challenge puts the slider back', (tester) async {
      // Senza il ripristino lo slider resterebbe sul valore più basso pur non
      // avendo salvato niente: sembrerebbe applicato.
      final h = _harness(stored: 40);
      addTearDown(h.dispose);

      await tester.pumpWidget(_wrap(h.container));
      await tester.pumpAndSettle();
      await _moveSliderTo(tester, 10);

      // Il dialog si chiude dalla via d'uscita "sicura": rinunciare lascia la
      // protezione dov'era, quindi è volutamente facile.
      await tester.tap(find.text(enL10n.challengeGiveUp));
      await tester.pumpAndSettle();

      expect(tester.widget<Slider>(find.byType(Slider)).value, 40.0);
      expect(find.text(enL10n.overlayTimerHeadline(40)), findsOneWidget);
      verifyNever(() => h.profileCh.setOverlayCountdownSeconds(any()));
    });
  });
}
