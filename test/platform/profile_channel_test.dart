import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/platform/profile_channel.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channelName = 'com.koru/profiles';
  late List<MethodCall> calls;

  void setMockHandler(Future<Object?> Function(MethodCall) handler) {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel(channelName),
      (call) async {
        calls.add(call);
        return handler(call);
      },
    );
  }

  void clearMockHandler() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel(channelName),
      null,
    );
  }

  setUp(() {
    calls = [];
  });

  tearDown(() {
    clearMockHandler();
  });

  group('ProfileChannel', () {
    test('notifyProfileChanged sends profileId argument', () async {
      setMockHandler((_) async => null);
      await ProfileChannel().notifyProfileChanged(42);
      expect(calls, hasLength(1));
      expect(calls.first.method, 'notifyProfileChanged');
      expect(calls.first.arguments, {'profileId': 42});
    });

    test('notifyProfileToggled(enabled=true) sends profileId + enabled',
        () async {
      setMockHandler((_) async => null);
      await ProfileChannel()
          .notifyProfileToggled(profileId: 7, enabled: true);
      expect(calls.first.method, 'notifyProfileToggled');
      expect(calls.first.arguments, {'profileId': 7, 'enabled': true});
    });

    test('notifyProfileToggled(enabled=false)', () async {
      setMockHandler((_) async => null);
      await ProfileChannel()
          .notifyProfileToggled(profileId: 7, enabled: false);
      expect(calls.first.arguments, {'profileId': 7, 'enabled': false});
    });

    test('setActiveFontId sends fontId argument', () async {
      setMockHandler((_) async => null);
      await ProfileChannel().setActiveFontId(2);
      expect(calls.first.method, 'setActiveFontId');
      expect(calls.first.arguments, {'fontId': 2});
    });

    test('setOverlayCountdownSeconds sends seconds argument', () async {
      setMockHandler((_) async => null);
      await ProfileChannel().setOverlayCountdownSeconds(20);
      expect(calls.first.method, 'setOverlayCountdownSeconds');
      expect(calls.first.arguments, {'seconds': 20});
    });

    test('multiple calls accumulate in order', () async {
      setMockHandler((_) async => null);
      final c = ProfileChannel();
      await c.notifyProfileChanged(1);
      await c.notifyProfileToggled(profileId: 2, enabled: true);
      expect(calls.map((m) => m.method).toList(), [
        'notifyProfileChanged',
        'notifyProfileToggled',
      ]);
    });
  });
}
