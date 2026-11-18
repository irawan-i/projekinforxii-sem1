import 'dart:io';
import 'dart:ui' as ui;

import 'package:common_ground/core/session.dart';
import 'package:common_ground/core/app_theme.dart';
import 'package:common_ground/data/forum_repository.dart';
import 'package:common_ground/data/models.dart';
import 'package:common_ground/data/preview_repository.dart';
import 'package:common_ground/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecoverableRepository extends PreviewRepository {
  bool offline = true;

  @override
  Future<List<Discussion>> discussions() async {
    if (offline) throw const ApiException('Cannot reach the club server.');
    return super.discussions();
  }
}

void main() {
  setUpAll(() async {
    final font = Platform.environment['UI_TEST_FONT'];
    if (font != null) {
      final loader = FontLoader('Roboto')
        ..addFont(
          Future.value(ByteData.sublistView(await File(font).readAsBytes())),
        );
      await loader.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    }
  });
  Future<void> start(
    WidgetTester tester,
    Session session, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('capture'),
        child: CommonGroundApp(session: session),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> capture(WidgetTester tester, String name) async {
    if (Platform.environment['CAPTURE_UI'] != '1') return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('capture')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('.impeccable/review/$name-widget.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  testWidgets('member replies with a stance and submits a report', (
    tester,
  ) async {
    final repo = PreviewRepository();
    final session = Session(repo, member: (await repo.members())[1]);
    await start(tester, session);
    await capture(tester, 'phone-light');
    await tester.ensureVisible(
      find.text('A good debate starts with how we listen.'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('A good debate starts with how we listen.'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Post reply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post reply'));
    await tester.pumpAndSettle();
    expect(find.text('Reply needs at least 2 characters.'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Against'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Against'));
    await tester.enterText(
      find.byType(TextFormField),
      'Listening matters, but we also need reliable evidence.',
    );
    await tester.ensureVisible(find.text('Post reply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post reply'));
    await tester.pumpAndSettle();
    expect((await repo.discussion(1)).replies.single.stance, 'Against');
    await tester.ensureVisible(find.byTooltip('Discussion actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Discussion actions'));
    await tester.pumpAndSettle();
    expect(find.text('Close discussion'), findsNothing);
    await tester.tap(find.text('Report discussion'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Please check the evidence in this discussion.',
    );
    await tester.pumpAndSettle();
    await capture(tester, 'phone-report');
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();
    expect(
      (await repo.reports()).single.reason,
      contains('check the evidence'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'admin closes discussions, reviews reports and suspends members',
    (tester) async {
      final repo = PreviewRepository();
      await repo.report('discussion', 1, 'Please review this discussion.');
      await start(tester, Session(repo, member: repo.member));
      await tester.ensureVisible(
        find.text('A good debate starts with how we listen.'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('A good debate starts with how we listen.'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Discussion actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close discussion'));
      await tester.pumpAndSettle();
      expect((await repo.discussion(1)).locked, isTrue);
      expect(find.byType(TextFormField), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Moderation').last);
      await tester.pumpAndSettle();
      await capture(tester, 'phone-moderation');
      await tester.tap(find.text('Mark reviewed'));
      await tester.pumpAndSettle();
      expect(await repo.reports(), isEmpty);
      final suspend = find.text('Suspend member').first;
      await tester.ensureVisible(suspend);
      await tester.pumpAndSettle();
      await tester.tap(suspend);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect((await repo.members())[1].suspended, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('error recovery and dark large-text layouts remain usable', (
    tester,
  ) async {
    final repo = RecoverableRepository();
    final session = Session(repo, member: repo.member, preview: true);
    session.setTheme(ThemeMode.dark);
    await start(tester, session, textScale: 2);
    await tester.ensureVisible(find.text('Try again'));
    await tester.pumpAndSettle();
    await capture(tester, 'phone-error-large-text');
    repo.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.text('A good debate starts with how we listen.'),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'phone-dark-large-text');
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop light layout exposes labeled accessible controls', (
    tester,
  ) async {
    final repo = PreviewRepository();
    final session = Session(repo, member: repo.member, preview: true);
    session.setTheme(ThemeMode.light);
    await start(tester, session, size: const Size(1440, 1000));
    final semantics = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    for (final brightness in Brightness.values) {
      final colors = AppStyle.theme(brightness).colorScheme;
      for (final pair in [
        [colors.onSurface, colors.surface],
        [colors.onPrimary, colors.primary],
        [colors.onPrimaryContainer, colors.primaryContainer],
      ]) {
        final values = pair.map((c) => c.computeLuminance()).toList()..sort();
        expect(
          (values.last + 0.05) / (values.first + 0.05),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
    await capture(tester, 'desktop-light');
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('language preference persists and tag filters combine', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repo = PreviewRepository();
    final session = Session(
      repo,
      member: repo.member,
      preview: true,
      locale: const Locale('en'),
    );
    await start(tester, session, size: const Size(1440, 1000));
    await tester.tap(find.widgetWithText(FilterChip, 'School life'));
    await tester.tap(find.widgetWithText(FilterChip, 'B.Indo'));
    await tester.pumpAndSettle();
    expect(
      find.text('Should schools replace homework with independent projects?'),
      findsOneWidget,
    );
    expect(find.text('Does AI belong in the classroom?'), findsNothing);
    await session.setLocale(const Locale('id'));
    await tester.pumpAndSettle();
    expect(find.text('Profil saya'), findsOneWidget);
    expect(
      find.widgetWithText(FilterChip, 'Kehidupan sekolah'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilterChip, 'English'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'B.Indo'), findsOneWidget);
    expect(
      find.text('Should schools replace homework with independent projects?'),
      findsOneWidget,
    );
    expect(
      (await SharedPreferences.getInstance()).getString('ui_locale'),
      'id',
    );
  });

  testWidgets(
    'compose requires topic and language and allows bilingual posts',
    (tester) async {
      final repo = PreviewRepository();
      await start(
        tester,
        Session(repo, member: repo.member, locale: const Locale('en')),
        size: const Size(1440, 1000),
      );
      await tester.tap(find.text('Start a discussion'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Publish discussion'));
      await tester.tap(find.text('Publish discussion'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Choose at least one topic and one language, up to six tags.',
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.widgetWithText(FilterChip, 'School life'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'School life'));
      await tester.tap(find.widgetWithText(FilterChip, 'B.Indo'));
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'A bilingual discussion topic',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'A thoughtful argument written by a student.',
      );
      await tester.ensureVisible(find.text('Publish discussion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publish discussion'));
      await tester.pumpAndSettle();
      final created = (await repo.discussions()).firstWhere(
        (d) => d.title == 'A bilingual discussion topic',
      );
      expect(created.tags.map((t) => t.slug).toSet(), {
        'school-life',
        'english',
        'b-indo',
      });
    },
  );
}
