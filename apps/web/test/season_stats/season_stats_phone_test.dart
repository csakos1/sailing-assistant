import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/season_stats/widgets/medal_table.dart';
import 'package:foretack_web/season_stats/widgets/season_overview_section.dart';
import 'package:race_archive_api/race_archive_api.dart';

import '../support/app_fonts.dart';
import '../support/open_season_stats.dart';
import '../support/phone_windows.dart';
import '../support/sample_summaries.dart';
import 'season_fixtures.dart';

// A Statisztika telefonon (ADR 0061 D9). A polar-tablazatot a
// season_polar_phone_test nezi, ezert itt a szerveren nincs polar.

void main() {
  setUpAll(loadAppFonts);

  const portrait = Size(412, 915);

  // Minden verseny dobogos (100%), az elso helyek szama ketjegyu, es ket
  // egtaj egyforman gyakori: ezek a leghosszabb ertekek. A hat ev tavja
  // osszesen negyjegyu, mint az eles archivumban.
  final races = [
    for (var year = 2021; year <= 2026; year++)
      for (var month = 1; month <= 12; month++)
        withStats(
          manualSummary(
            'badacsonytomaj-$year-$month',
            date: '$year-${month.toString().padLeft(2, '0')}-14',
            result: RaceResultInput(
              classPlace: const FinishPlace(1),
              overallPlace: FinishPlace(1 + month % 3),
            ),
          ),
          enteredStats(
            distanceMeters: 48000,
            avgSpeedMps: 3.1,
            maxSpeedMps: 6.1,
            avgWindMps: 5,
            maxWindMps: 13.5,
            windPoint: month.isEven
                ? CompassPoint.westSouthWest
                : CompassPoint.westNorthWest,
          ),
        ),
  ];

  Future<void> chooseAllYears(WidgetTester tester) async {
    await tester.tap(find.text('ÖSSZES'));
    await tester.pumpAndSettle();
  }

  for (final window in phoneWindows) {
    testWidgets('fits a year in a $window window', (tester) async {
      // ACT: a lap elore felepul, igy minden szakasz tulcsordulasa hiba
      await openSeasonStats(tester, races: races, window: window);

      // ASSERT
      expect(find.text('100%', skipOffstage: false), findsWidgets);
      expect(
        find.text('NyDNy / NyÉNy', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('fits every year in a $window window', (tester) async {
      // ACT
      await openSeasonStats(tester, races: races, window: window);
      await chooseAllYears(tester);

      // ASSERT
      expect(find.byType(MedalTable, skipOffstage: false), findsOneWidget);
      expect(find.text('Össz.', skipOffstage: false), findsOneWidget);
    });
  }

  testWidgets('shows a year of the medal table in two lines', (tester) async {
    // ACT
    await openSeasonStats(
      tester,
      races: races,
      window: const Size(412, 3000),
    );
    await chooseAllYears(tester);

    // ASSERT: az ermek az ev alatt, az abszolut az indulasok alatt
    Finder inTable(Finder matching) =>
        find.descendant(of: find.byType(MedalTable), matching: matching);
    final year = tester.getRect(inTable(find.text('2026')));
    final starts = tester.getRect(inTable(find.text('12')).first);
    final classHeading = tester.getRect(inTable(find.text('OSZTÁLYBAN')));
    final overallHeading = tester.getRect(inTable(find.text('ABSZOLÚT')));
    expect(starts.center.dy, closeTo(year.center.dy, 2));
    expect(starts.left, closeTo(overallHeading.left, 1));
    expect(year.left, closeTo(classHeading.left, 1));
    // Az ev termese ugyanazt mutatna, mint az ermek szamai.
    expect(find.text('AZ ÉV TERMÉSE'), findsNothing);
    expect(inTable(find.textContaining('dobogós helyezés')), findsNothing);
  });

  testWidgets('opens a year from anywhere in its two lines', (tester) async {
    // ARRANGE
    await openSeasonStats(
      tester,
      races: races,
      window: const Size(412, 3000),
    );
    await chooseAllYears(tester);

    // ACT: a masodik sor, a 2024-es ev ala
    final year = tester.getRect(
      find.descendant(
        of: find.byType(MedalTable),
        matching: find.text('2024'),
      ),
    );
    await tester.tapAt(year.bottomLeft + const Offset(200, 16));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.byType(MedalTable), findsNothing);
    expect(find.byType(SeasonOverviewSection), findsOneWidget);
  });

  testWidgets('puts the records of the track in two columns', (tester) async {
    // ACT
    await openSeasonStats(
      tester,
      races: races,
      window: Size(portrait.width, 3000),
    );

    // ASSERT
    Offset topLeftOf(String text) => tester.getTopLeft(find.text(text));
    final longest = topLeftOf('LEGHOSSZABB TÁV');
    expect(topLeftOf('ÁTLAGSEBESSÉG').dy, longest.dy);
    expect(topLeftOf('LEGGYORSABB VERSENY').dx, longest.dx);
    expect(topLeftOf('LEGGYORSABB VERSENY').dy, greaterThan(longest.dy));
  });

  testWidgets('leaves the number of starts to the strip', (tester) async {
    // ACT
    await openSeasonStats(
      tester,
      races: races,
      window: Size(portrait.width, 3000),
    );

    // ASSERT
    expect(find.textContaining('indulásból'), findsNothing);
  });
}
