import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/app/app_bar_menu.dart';
import 'package:foretack_web/app/web_layout.dart';
import 'package:foretack_web/auth/account_menu.dart';
import 'package:foretack_web/race_edit/manual_race_editor_screen.dart';
import 'package:foretack_web/race_import/import_dialog.dart';
import 'package:foretack_web/race_log/widgets/log_app_bar_button.dart';
import 'package:foretack_web/race_log/widgets/log_app_bar_icon_button.dart';
import 'package:race_archive_api/race_archive_api.dart';

import '../support/app_fonts.dart';
import '../support/phone_windows.dart';
import '../support/pump_log.dart';

// A naplo fejlece telefonon (ADR 0061 D3, Addendum 1).

void main() {
  setUpAll(loadAppFonts);

  const portrait = Size(412, 915);

  // A cim levagas nelkul: a kirajzolt bekezdes nem lepi tul a helyet.
  bool isTitleWhole(WidgetTester tester) => !tester
      .renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Versenynapló'),
          matching: find.byType(RichText),
        ),
      )
      .didExceedMaxLines;

  for (final window in phoneWindows) {
    for (final role in UserRole.values) {
      testWidgets('the ${role.name} header fits a $window window', (
        tester,
      ) async {
        // ACT
        await pumpLog(tester, window: window, role: role);

        // ASSERT
        expect(isTitleWhole(tester), isTrue);
        expect(find.text('Statisztika'), findsOneWidget);
        expect(find.byType(AccountMenu), findsOneWidget);
        expect(
          find.byTooltip('További műveletek'),
          role == UserRole.owner ? findsOneWidget : findsNothing,
        );
        expect(find.text('Export'), findsNothing);
        expect(find.text('Új verseny'), findsNothing);
        expect(find.text('Feltöltés'), findsNothing);
        for (final button in [
          ...tester.renderObjectList<RenderBox>(find.byType(LogAppBarButton)),
          ...tester.renderObjectList<RenderBox>(
            find.byType(LogAppBarIconButton),
          ),
        ]) {
          final right = button.localToGlobal(Offset(button.size.width, 0)).dx;
          expect(right, lessThanOrEqualTo(window.width));
          expect(
            button.size.height,
            greaterThanOrEqualTo(WebLayout.touchTargetHeight),
          );
        }
      });
    }
  }

  testWidgets('the menu of the owner starts the export', (tester) async {
    // ARRANGE
    final downloads = <String>[];
    await pumpLog(tester, window: portrait, download: downloads.add);

    // ACT
    await tester.tap(find.byTooltip('További műveletek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export'));
    await tester.pumpAndSettle();

    // ASSERT: a menu be is csukodott
    expect(downloads, [exportPath]);
    expect(find.text('Export'), findsNothing);
  });

  testWidgets('the menu of the owner opens the editor of a new race', (
    tester,
  ) async {
    // ARRANGE
    await pumpLog(tester, window: portrait);

    // ACT
    await tester.tap(find.byTooltip('További műveletek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Új verseny'));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.byType(ManualRaceEditorScreen), findsOneWidget);
  });

  testWidgets('the menu of the owner opens the upload dialog', (tester) async {
    // ARRANGE
    await pumpLog(tester, window: portrait);

    // ACT
    await tester.tap(find.byTooltip('További műveletek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feltöltés'));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.byType(ImportDialog), findsOneWidget);
  });

  testWidgets('the account menu is reachable on a phone', (tester) async {
    // ARRANGE
    await pumpLog(tester, window: portrait);

    // ACT
    await tester.tap(find.byTooltip('Akos'));
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.text('Kijelentkezés'), findsOneWidget);
    // A menu nem tapad a kepernyo szelere.
    expect(
      tester.getRect(find.byType(AppBarMenuItem)).right,
      lessThan(portrait.width),
    );
  });
}
