import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/data/database/app_database.dart';
import 'package:koru/data/models/profile_model.dart';
import 'package:koru/domain/entities/overlay_config.dart';
import 'package:koru/presentation/providers/app_list_provider.dart';
import 'package:koru/presentation/providers/profile_providers.dart';
import 'package:koru/presentation/screens/profiles/sub_screens/overlay_designer_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../../_helpers/l10n_test_utils.dart';
import '../../../_helpers/widget_test_utils.dart';

class _FakeRelation extends Fake implements AppProfileRelation {
  @override
  String get packageName => 'com.x';
  @override
  bool get isEnabled => true;
  @override
  String? get overlayConfigJson =>
      const OverlayConfig(messageTitle: 'Respira').toJsonString();
}

class _FakeProfile extends Fake implements Profile {
  @override
  bool get isEnabled => false;
}

void main() {
  testWidgets('carica la config salvata e l\'anteprima segue ciò che scrivi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await pumpKoruWidgetNoSettle(
      tester,
      const OverlayDesignerScreen(profileId: 1, packageName: 'com.x'),
      overrides: [
        installedAppsProvider.overrideWith((ref) async => const []),
        profileByIdProvider(1).overrideWith(
          (ref) async =>
              ProfileModel(data: _FakeProfile(), apps: [_FakeRelation()]),
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 100));
    // Anteprima + campo di testo.
    expect(find.text('Respira'), findsWidgets);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, enL10n.overlayDesignerSubtitleField),
      'Ne vale la pena?',
    );
    await tester.pump();
    expect(
      find.text('Ne vale la pena?', skipOffstage: false),
      findsAtLeastNWidgets(1),
    );
    expect(tester.takeException(), isNull);
  });
}
