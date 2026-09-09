import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/hive_keys.dart';
import 'package:koru/presentation/providers/overlay_countdown_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../_helpers/provider_test_utils.dart';

void main() {
  /// Stub della lettura Hive che alimenta `build()`.
  void stubStored(TestHarness h, int value) {
    when(
      () => h.hive.getInt(
        HiveKeys.settingsBox,
        HiveKeys.overlayCountdownSeconds,
        defaultValue: any(named: 'defaultValue'),
      ),
    ).thenReturn(value);
  }

  group('OverlayCountdownNotifier', () {
    test('the default is the minimum', () {
      // Chi non tocca l'impostazione deve vedere esattamente il countdown che
      // l'overlay aveva prima che esistesse.
      expect(kOverlayCountdownDefaultSeconds, kOverlayCountdownMinSeconds);
      expect(kOverlayCountdownMinSeconds, 8);
    });

    test('build() reads the stored value from the settings box', () {
      final h = buildTestContainer();
      addTearDown(h.dispose);
      stubStored(h, 30);

      expect(h.container.read(overlayCountdownProvider), 30);
    });

    test('build() clamps a stored value below the minimum', () {
      // Preferenza scritta da una versione precedente o arrivata da un
      // restore: non deve poter portare il countdown sotto la soglia.
      final h = buildTestContainer();
      addTearDown(h.dispose);
      stubStored(h, 3);

      expect(h.container.read(overlayCountdownProvider), 8);
    });

    test('build() clamps a stored value above the maximum', () {
      final h = buildTestContainer();
      addTearDown(h.dispose);
      stubStored(h, 9999);

      expect(
        h.container.read(overlayCountdownProvider),
        kOverlayCountdownMaxSeconds,
      );
    });

    test('set() persists to hive, updates state and notifies native', () async {
      final h = buildTestContainer();
      addTearDown(h.dispose);
      stubStored(h, 8);
      when(() => h.hive.put(any(), any(), any())).thenAnswer((_) async {});

      expect(h.container.read(overlayCountdownProvider), 8);

      await h.container.read(overlayCountdownProvider.notifier).set(25);

      expect(h.container.read(overlayCountdownProvider), 25);
      verify(
        () => h.hive.put(
          HiveKeys.settingsBox,
          HiveKeys.overlayCountdownSeconds,
          25,
        ),
      ).called(1);
      // Il processo di enforcement non legge Hive: senza questa chiamata la
      // preferenza resterebbe puramente decorativa fino al riavvio.
      verify(() => h.profileCh.setOverlayCountdownSeconds(25)).called(1);
    });

    test('set() clamps below the minimum before persisting', () async {
      final h = buildTestContainer();
      addTearDown(h.dispose);
      stubStored(h, 20);
      when(() => h.hive.put(any(), any(), any())).thenAnswer((_) async {});

      await h.container.read(overlayCountdownProvider.notifier).set(1);

      expect(h.container.read(overlayCountdownProvider), 8);
      verify(
        () => h.hive.put(
          HiveKeys.settingsBox,
          HiveKeys.overlayCountdownSeconds,
          8,
        ),
      ).called(1);
      verify(() => h.profileCh.setOverlayCountdownSeconds(8)).called(1);
    });

    test('set() survives a failing platform channel', () async {
      // Fire-and-forget: il native che non risponde non deve far fallire il
      // salvataggio della preferenza (viene ri-asserita al prossimo avvio).
      final h = buildTestContainer();
      addTearDown(h.dispose);
      stubStored(h, 8);
      when(() => h.hive.put(any(), any(), any())).thenAnswer((_) async {});
      // Future che completa con errore, come farebbe un MethodChannel il cui
      // handler nativo non e' registrato — non un throw sincrono.
      when(() => h.profileCh.setOverlayCountdownSeconds(any())).thenAnswer(
        (_) async => throw Exception('channel down'),
      );

      await h.container.read(overlayCountdownProvider.notifier).set(15);

      expect(h.container.read(overlayCountdownProvider), 15);
    });
  });
}
