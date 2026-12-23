import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/presentation/widgets/permission_list.dart';

import '../../_helpers/l10n_test_utils.dart';
import '../../_helpers/widget_test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.koru/permissions');
  late Map<String, bool> granted;
  late List<String> calls;

  setUp(() {
    granted = {'accessibility': true};
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          if (call.method == 'checkAllPermissions') return granted;
          if (call.method == 'requestNotificationPermission') {
            granted = {...granted, 'notifications': true};
            return true;
          }
          return null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  testWidgets('chi è già concesso non mostra il pulsante', (tester) async {
    await pumpKoruWidget(
      tester,
      PermissionList(permissions: KoruPermission.mandatory),
    );
    expect(find.text(enL10n.permGrant), findsNWidgets(2));
    expect(find.text(enL10n.permRequiredBadge), findsNWidgets(2));
  });

  testWidgets('lo stato si aggiorna dopo il dialog, senza un resume', (
    tester,
  ) async {
    await pumpKoruWidget(
      tester,
      const PermissionList(permissions: [KoruPermission.notifications]),
    );
    await tester.tap(find.text(enL10n.permGrant));
    await tester.pumpAndSettle();
    expect(calls, contains('requestNotificationPermission'));
    expect(find.text(enL10n.permGrant), findsNothing);
  });
}
