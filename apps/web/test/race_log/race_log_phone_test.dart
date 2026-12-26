import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_ui/foretack_ui.dart';
import 'package:foretack_web/app/web_app_bar.dart';
import 'package:foretack_web/race_log/table/race_table.dart';
import 'package:foretack_web/race_log/widgets/log_period_band.dart';
import 'package:foretack_web/race_log/widgets/log_view_toggle.dart';
import 'package:foretack_web/yearbook/yearbook_button.dart';

import '../support/app_fonts.dart';
import '../support/phone_windows.dart';
import '../support/pump_log.dart';

// A naplo torzse telefonon (ADR 0061 D4-D6): csak lista, a fejlec vele
// gorog.

void main() {
  setUpAll(loadAppFonts);

  const portrait = Size(412, 915);
  const wide = Size(1280, 1000);

  for (final window in phoneWindows) {
    testWidgets('fits a $window window without the view toggle', (
      tester,
    ) async {
      // ACT
      await pumpLog(tester, window: window);

      // ASSERT: a tulcsordulas magatol hiba lenne
      expect(find.byType(YearbookButton), findsOneWidget);
      expect(find.byType(LogViewToggle), findsNothing);
      // A sav hattere szeletol szeleig er, elforditva is.
      expect(tester.getSize(find.byType(LogPeriodBand)).width, window.width);
    });

    testWidgets('scrolls the header away in a $window window', (
      tester,
    ) async {
      // ARRANGE
      await pumpLog(tester, window: window);

      // ACT
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      // ASSERT: csak a felso sor marad
      expect(find.byType(YearbookButton), findsNothing);
      expect(tester.getTopLeft(find.byType(WebAppBar)), Offset.zero);
      expect(find.byType(RaceLogRow), findsWidgets);
    });
  }

  testWidgets('puts the all-years option on the row of the count', (
    tester,
  ) async {
    // ACT
    await pumpLog(tester, window: portrait);

    // ASSERT
    final count = tester.getCenter(find.text('12 VERSENY').first);
    final allYears = tester.getRect(find.text('ÖSSZES'));
    expect(allYears.center.dy, closeTo(count.dy, 1));
    expect(allYears.right, closeTo(portrait.width - 20, 1));
  });

  testWidgets('switches the year and shows every year', (tester) async {
    // ARRANGE
    await pumpLog(tester, window: portrait);

    // ACT
    await tester.tap(find.text('2024'));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.text('Kezi kekszalag2024'), findsOneWidget);

    // ACT
    await tester.tap(find.text('ÖSSZES'));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.text('2021–2026'), findsOneWidget);
    expect(find.text('17 VERSENY'), findsOneWidget);
    expect(find.text('ÖSSZES'), findsNothing);
  });

  testWidgets('keeps the chosen table for when the window grows back', (
    tester,
  ) async {
    // ARRANGE
    await pumpLog(tester, window: wide);
    await tester.tap(find.text('Táblázat'));
    await tester.pumpAndSettle();
    expect(find.byType(RaceTable), findsOneWidget);

    // ACT
    tester.view.physicalSize = portrait;
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.byType(RaceTable), findsNothing);
    expect(find.byType(RaceLogRow), findsWidgets);

    // ACT
    tester.view.physicalSize = wide;
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.byType(RaceTable), findsOneWidget);
  });
}
