import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_ui/foretack_ui.dart';
import 'package:foretack_web/app/web_app_bar.dart';
import 'package:race_archive_api/race_archive_api.dart';

import '../polar/polar_fixtures.dart';
import '../support/app_fonts.dart';
import '../support/open_race_detail.dart';
import '../support/phone_windows.dart';
import '../support/sample_summaries.dart';

// A reszletezo telefonon (ADR 0061 D8). A trackek szandekosan uresek, hogy a
// TrackMap ne toltson csempet.

void main() {
  setUpAll(loadAppFonts);

  const portrait = Size(412, 915);

  // A leghosszabb ertekek, amik az archivumban elofordulhatnak.
  final start = DateTime(2026, 7, 23, 9, 0, 5);
  final longResult = RaceResultInput(
    classPlace: const FinishPlace(38),
    classFleetSize: 142,
    overallPlace: const Dnf(),
    overallFleetSize: 562,
    monohullPlace: const FinishPlace(112),
    monohullFleetSize: 498,
    ysNumberHundredths: 11590,
    officialStart: start,
    officialFinish: start.add(
      const Duration(hours: 26, minutes: 47, seconds: 38),
    ),
    prize: 'Az osztaly harmadik helye',
    summary: 'Gyenge szel, hosszu ejszaka.',
  );
  const longStats = PolarStats(
    measuredSeconds: 90000,
    avgPct: 103.1,
    medianPct: 105.4,
    p90Pct: 122.2,
    p99Pct: 131.8,
    bestFivePct: 136.7,
    shareAtLeast90: 1,
    shareAtLeast100: 0.545,
  );

  RaceDetail telemetryDetail({RaceResultInput? result}) => RaceDetail(
    summary: telemetrySummary(
      'horvath',
      start: start,
      hours: 27,
      distanceMeters: 162600,
      maxSpeedMps: 9.3,
      result: result,
    ),
    telemetry: TelemetryRaceData(
      race:
          Race.create(
                id: 'horvath',
                name: 'Horvath',
                marks: const [
                  Mark(
                    sequence: 1,
                    name: 'Balatonkenesei fordulo hosszu nevvel',
                    position: Coordinate(latitude: 47.0186, longitude: 18.1092),
                  ),
                ],
              )
              .start(at: start)
              .roundCurrentMark(
                at: start.add(const Duration(hours: 3)),
              ),
      trackPoints: const [],
      roundings: const [],
    ),
  );

  Future<void> openPhone(
    WidgetTester tester,
    RaceDetail detail, {
    Size window = portrait,
    PolarStats? stats,
  }) => openRaceDetail(
    tester,
    window: window,
    listed: detail.summary,
    detail: () => polarJson(encodeRaceDetail(detail)),
    polar: () => polarJson(
      encodeRacePolarDetail(
        RacePolarDetail(
          row: samplePolarRow(
            detail.summary.id,
            stats: stats,
            rank: stats == null ? null : 11,
          ),
          rankedCount: 18,
        ),
      ),
    ),
  );

  // A lista lustan epit, ezert minden blokkot vegig kell gorgetni: a
  // tulcsordulas magatol hiba.
  Future<void> scrollToEnd(WidgetTester tester) async {
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    while (position.pixels < position.maxScrollExtent) {
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
    }
  }

  double topOf(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  for (final window in phoneWindows) {
    testWidgets('fits a telemetry race in a $window window', (tester) async {
      // ACT
      await openPhone(
        tester,
        telemetryDetail(result: longResult),
        window: window,
        stats: longStats,
      );
      await scrollToEnd(tester);

      // ASSERT: a lap vegeig ertunk, es csak a felso sor marad fent
      expect(find.text('Gyenge szel, hosszu ejszaka.'), findsOneWidget);
      expect(tester.getTopLeft(find.byType(WebAppBar)), Offset.zero);
    });

    testWidgets('fits a manual race with few data in a $window window', (
      tester,
    ) async {
      // ACT
      final detail = RaceDetail(
        summary: manualSummary('m1', date: '2025-08-23'),
      );
      await openPhone(tester, detail, window: window);
      await scrollToEnd(tester);

      // ASSERT
      expect(find.text('Eredmény még nincs rögzítve.'), findsOneWidget);
    });
  }

  testWidgets('puts the rank above the average and the median', (
    tester,
  ) async {
    // ACT
    await openPhone(tester, telemetryDetail(), stats: longStats);

    // ASSERT
    expect(topOf(tester, 'ÁTLAG'), greaterThan(topOf(tester, '11.')));
    expect(topOf(tester, 'ÁTLAG'), topOf(tester, 'MEDIÁN'));
    // Ket egyforma cella: a median a kepernyo kozepen kezdodik.
    expect(
      tester.getTopLeft(find.text('MEDIÁN')).dx,
      closeTo(portrait.width / 2 + 20, 1),
    );
  });

  testWidgets('breaks the polar strip after the third cell', (tester) async {
    // ACT
    await openPhone(tester, telemetryDetail(), stats: longStats);

    // ASSERT
    expect(topOf(tester, 'P90'), topOf(tester, 'LEGJOBB 5 MP'));
    expect(topOf(tester, '90% FELETT'), greaterThan(topOf(tester, 'P90')));
    expect(topOf(tester, '90% FELETT'), topOf(tester, '100% FELETT'));
  });

  testWidgets('shows the official data in pairs', (tester) async {
    // ACT: magas ablak, hogy a lusta lista mindet felepitse
    await openPhone(
      tester,
      telemetryDetail(result: longResult),
      window: const Size(412, 3000),
      stats: longStats,
    );

    // ASSERT: a '+1 NAP' miatt a par egy pixelt elcsuszik
    expect(
      topOf(tester, 'HIVATALOS RAJT'),
      closeTo(topOf(tester, 'YS-SZÁM'), 2),
    );
    expect(
      topOf(tester, 'HIVATALOS BEFUTÁS'),
      greaterThan(topOf(tester, 'YS-SZÁM') + 40),
    );
    expect(
      topOf(tester, 'MENETIDŐ'),
      closeTo(topOf(tester, 'HIVATALOS BEFUTÁS'), 2),
    );
  });

  for (final (window, height) in const [
    // Az ablak fele.
    (Size(412, 915), 457.5),
    // Elforditva a fele tul alacsony lenne.
    (Size(915, 412), 240.0),
    // Egy magas, keskeny ablakban sem no a szeles nezet kartyaja fole.
    (Size(412, 3000), 560.0),
    // A szeles nezet nem valtozik.
    (Size(1280, 3000), 560.0),
  ]) {
    testWidgets('makes the map $height tall in a $window window', (
      tester,
    ) async {
      // ACT
      await openPhone(tester, telemetryDetail(), window: window);
      await tester.scrollUntilVisible(find.byType(TrackMap), 200);
      await tester.pumpAndSettle();

      // ASSERT
      expect(tester.getSize(find.byType(TrackMap)).height, height);
    });
  }
}
