import 'package:flutter_test/flutter_test.dart';
import 'package:koru/domain/entities/overlay_config.dart';

void main() {
  group('OverlayConfig', () {
    test('defaults', () {
      const config = OverlayConfig.defaults;
      expect(config.backgroundColorHex, '#5C8262');
      expect(config.countdownSeconds, 8);
      expect(config.allowBypassAfterCountdown, isTrue);
    });

    test('JSON roundtrip preserves all fields', () {
      const config = OverlayConfig(
        backgroundColorHex: '#5C8262',
        messageTitle: 'Pause',
        messageSubtitle: 'Breathe',
        countdownSeconds: 12,
        shakeEnabled: true,
        allowBypassAfterCountdown: false,
      );
      final restored = OverlayConfig.fromJsonString(config.toJsonString());
      expect(restored.backgroundColorHex, '#5C8262');
      expect(restored.messageTitle, 'Pause');
      expect(restored.messageSubtitle, 'Breathe');
      expect(restored.countdownSeconds, 12);
      expect(restored.shakeEnabled, isTrue);
      expect(restored.allowBypassAfterCountdown, isFalse);
    });

    test('fromJsonString falls back to defaults on malformed input', () {
      final restored = OverlayConfig.fromJsonString('{not json');
      expect(
        restored.backgroundColorHex,
        OverlayConfig.defaults.backgroundColorHex,
      );
    });

    // La derivazione hex → Color è migrata nell'estensione di presentation
    // `OverlayConfigStyle.backgroundColor` (ARCH-07: domain libero da
    // Flutter). Test relativo in
    // test/presentation/screens/block_overlay/overlay_config_style_test.dart.

    test('withMessages: null svuota davvero il testo', () {
      const c = OverlayConfig(messageTitle: 'Pausa', countdownSeconds: 20);
      final cleared = c.withMessages();
      expect(cleared.messageTitle, isNull);
      expect(cleared.countdownSeconds, 20);
    });

    test('isWeakenedBy vede solo le modifiche che facilitano lo skip', () {
      const c = OverlayConfig(countdownSeconds: 20);
      expect(c.isWeakenedBy(c.copyWith(countdownSeconds: 10)), isTrue);
      expect(c.isWeakenedBy(c.copyWith(countdownSeconds: 30)), isFalse);
      final locked = c.copyWith(allowBypassAfterCountdown: false);
      expect(c.isWeakenedBy(locked), isFalse);
      expect(locked.isWeakenedBy(c), isTrue);
      expect(locked.isWeakenedBy(locked.copyWith(countdownSeconds: 8)), isFalse);
    });
  });
}
