import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:common_ground/core/session.dart';
import 'package:common_ground/data/preview_repository.dart';
import 'package:common_ground/main.dart';

void main() {
  testWidgets('login validates input and exposes registration', (tester) async {
    await tester.pumpWidget(
      CommonGroundApp(session: Session(PreviewRepository())),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    await tester.ensureVisible(find.text('New here? Create an account'));
    await tester.tap(find.text('New here? Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Display name'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('forum filters and profile editing work on compact layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = PreviewRepository();
    final session = Session(repo, member: repo.member, preview: true);
    await tester.pumpWidget(CommonGroundApp(session: session));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'no-matching-motion');
    await tester.pumpAndSettle();
    expect(find.text('No discussions match these filters.'), findsOneWidget);
    await tester.tap(find.text('My profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'New Club Name');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    expect(session.member!.name, 'New Club Name');
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop uses rail and compose publishes a discussion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = PreviewRepository();
    await tester.pumpWidget(
      CommonGroundApp(session: Session(repo, member: repo.member)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.tap(find.text('Start a discussion'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'School life'));
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Should our club meet twice a week?',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'More meetings could give everyone time to develop a stronger argument.',
    );
    await tester.ensureVisible(find.text('Publish discussion'));
    await tester.tap(find.text('Publish discussion'));
    await tester.pumpAndSettle();
    expect(find.text('Should our club meet twice a week?'), findsOneWidget);
    expect((await repo.discussions()).length, 5);
    expect(tester.takeException(), isNull);
  });
}
