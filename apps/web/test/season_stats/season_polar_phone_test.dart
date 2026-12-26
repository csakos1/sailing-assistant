import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/polar/widgets/polar_phone_table.dart';
import 'package:foretack_web/race_detail/race_detail_screen.dart';
import 'package:foretack_web/season_stats/widgets/season_overview_section.dart';
import 'package:race_archive_api/race_archive_api.dart';

import '../polar/polar_fixtures.dart';
import '../support/app_fonts.dart';
import '../support/open_season_stats.dart';
import '../support/phone_windows.dart';
import '../support/sample_summaries.dart';

// A polar-tablazat telefonon (ADR 0061 D10), a teljes appon at.

void main() {
  setUpAll(loadAppFonts);

  final summaries = [
    telemetrySummary('lelle', start: DateTime(2026, 8, 22, 11)),
    manualSummary('m25', date: '2025-08-23'),
  ];

  const longName = 'BAHART Regatta Balatonszemes, masodik futam';

  // Az atlag is, a median is 100 folott: ezek a legszelesebb szamok.
  final table = SeasonPolarTable(
    year: 2026,
    rows: [
      samplePolarRow('lelle', stats: samplePolarStats(), rank: 1),
      samplePolarRow(
        longName,
        day: '2026-07-18',
        stats: samplePolarStats(avgPct: 103.1),
        rank: 12,
        isApproximate: true,
      ),
      samplePolarRow('rovid', day: '2026-06-16'),
      samplePolarRow(
        'uj',
        day: '2026-05-05',
        cacheState: PolarCacheState.missing,
      ),
    ],
    rankedCount: 2,
    raceAverage: samplePolarStats(avgPct: 71.7),
    timeWeighted: samplePolarStats(avgPct: 67.5),
  );

  final seasons = [
    SeasonPolarSummary(
      year: 2026,
      raceCount: 18,
      timeWeighted: samplePolarStats(avgPct: 101.4),
    ),
    const SeasonPolarSummary(year: 2025, raceCount: 11),
  ];

  Future<void> open(WidgetTester tester, Size window) => openSeasonStats(
    tester,
    races: summaries,
    season: () => polarJson(encodeSeasonPolarTable(table)),
    seasons: () => polarJson(encodeSeasonPolarSummaries(seasons)),
    window: window,
  );

  Future<void> chooseAllYears(WidgetTester tester) async {
    await tester.tap(find.text('ÖSSZES'));
    await tester.pumpAndSettle();
  }

  // A telefon ablakaban a tablazat a kepernyo alatt van, de felepul.
  Finder inTable(String text) => find.descendant(
    of: find.byType(PolarPhoneTable, skipOffstage: false),
    matching: find.text(text, skipOffstage: false),
    skipOffstage: false,
  );

  // Eleg magas ablak, hogy a tablazat gorgetes nelkul latsszon.
  const tallPhone = Size(360, 4000);

  for (final window in phoneWindows) {
    testWidgets('fits a year in a $window window', (tester) async {
      // ACT: a lap elore felepul, igy a tablazat tulcsordulasa hiba
      await open(tester, window);

      // ASSERT: a verseny neve latszik, nem nulla szeles
      final name = tester.getSize(inTable('Verseny lelle'));
      expect(name.width, greaterThan(80));
      expect(inTable('103,1'), findsOneWidget);
    });

    testWidgets('fits every year in a $window window', (tester) async {
      // ACT
      await open(tester, window);
      await chooseAllYears(tester);

      // ASSERT
      expect(inTable('18 vers.'), findsOneWidget);
      expect(inTable('101,4'), findsOneWidget);
    });
  }

  testWidgets('puts each number under its own heading', (tester) async {
    // ACT
    await open(tester, tallPhone);

    // ASSERT
    double leftOf(String text) => tester.getTopLeft(inTable(text).first).dx;
    double topOf(String text) => tester.getTopLeft(inTable(text).first).dy;
    expect(leftOf('83,6'), leftOf('ÁTLAG %'));
    expect(leftOf('85,2'), leftOf('MEDIÁN %'));
    expect(leftOf('40,1'), leftOf('90% FELETT'));
    expect(leftOf('Verseny lelle'), leftOf('VERSENY'));
    expect(topOf('83,6'), greaterThan(topOf('Verseny lelle')));
    // Az osszesitok szamai is ezekben az oszlopokban allnak.
    expect(leftOf('67,5'), leftOf('ÁTLAG %'));
    expect(leftOf('Időre súlyozva'), leftOf('RANG'));
  });

  testWidgets('leaves the other numbers to the race detail', (tester) async {
    // ACT
    await open(tester, tallPhone);

    // ASSERT: P90, legjobb 5 mp es a menetido nincs a tablazatban
    expect(inTable('102,2'), findsNothing);
    expect(inTable('116,7'), findsNothing);
    expect(inTable('2 ó 53 p'), findsNothing);
  });

  testWidgets('says why a race has no numbers', (tester) async {
    // ACT
    await open(tester, tallPhone);

    // ASSERT: az ok a szamok helyen all, hianyjel nincs mellette
    final firstColumn = tester.getTopLeft(inTable('ÁTLAG %')).dx;
    for (final reason in ['kevés adat', 'még nincs számolva']) {
      final text = inTable(reason);
      expect(tester.getTopLeft(text).dx, firstColumn);
    }
    expect(inTable('—'), findsNothing);
  });

  testWidgets('shows dashes for a year without numbers', (tester) async {
    // ACT
    await open(tester, tallPhone);
    await chooseAllYears(tester);

    // ASSERT
    expect(inTable('11 vers.'), findsOneWidget);
    expect(inTable('—'), findsNWidgets(3));
  });

  testWidgets('marks and explains an approximate race', (tester) async {
    // ARRANGE
    await open(tester, tallPhone);
    expect(inTable('08.22.'), findsOneWidget);

    // ACT: telefonon a magyarazat hosszu nyomasra jon elo
    await tester.longPress(inTable('≈ 07.18.'));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.textContaining('nincs hivatalos rajt'), findsOneWidget);
  });

  testWidgets('opens the race detail from the line of numbers', (
    tester,
  ) async {
    // ARRANGE
    await open(tester, tallPhone);

    // ACT
    await tester.tap(inTable('83,6'));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.byType(RaceDetailScreen), findsOneWidget);
    expect(find.text('Verseny lelle'), findsOneWidget);
  });

  testWidgets('switches to a year from its row', (tester) async {
    // ARRANGE
    await open(tester, tallPhone);
    await chooseAllYears(tester);

    // ACT
    await tester.tap(inTable('101,4'));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.byType(SeasonOverviewSection), findsOneWidget);
    expect(inTable('Verseny lelle'), findsOneWidget);
  });
}
