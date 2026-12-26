import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_ui/foretack_ui.dart';
import 'package:foretack_web/app/localization_delegates.dart';
import 'package:foretack_web/app/new_tab_provider.dart';
import 'package:foretack_web/l10n/web_localizations.dart';
import 'package:foretack_web/yearbook/yearbook_button.dart';
import 'package:foretack_web/yearbook/yearbook_style.dart';

import '../support/app_fonts.dart';

// Az evkonyv gombja onmagaban (ADR 0059 D5); a helyet a naplon a
// race_log_screen_test nezi.

void main() {
  // A hajo nevenek magassaga es kozepe csak valodi betuvel merheto.
  setUpAll(loadAppFonts);

  final boatName = find.text('LOLA');
  final title = find.text(' ÉVKÖNYV 2026');

  Future<void> pumpButton(
    WidgetTester tester, {
    double width = 1280,
    NewTabOpener open = _ignoreTab,
  }) async {
    tester.view
      ..physicalSize = Size(width, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [newTabProvider.overrideWithValue(open)],
        child: MaterialApp(
          theme: foretackTheme,
          localizationsDelegates: webLocalizationsDelegates,
          supportedLocales: WebLocalizations.supportedLocales,
          home: const Scaffold(body: Column(children: [YearbookButton()])),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Rect buttonRect(WidgetTester tester) => tester.getRect(
    find.descendant(
      of: find.byType(YearbookButton),
      matching: find.byType(TextButton),
    ),
  );

  testWidgets('opens the yearbook in a new tab', (tester) async {
    // ARRANGE
    final opened = <String>[];
    await pumpButton(tester, open: opened.add);

    // ACT
    await tester.tap(title);
    await tester.pump();

    // ASSERT: az archivum cookie-ja csak ugyanazon az origon megy at
    expect(opened, ['/evkonyv/']);
  });

  testWidgets('sets only the boat name in the hull lettering', (tester) async {
    // ACT
    await pumpButton(tester);

    // ASSERT: a hajo betujeben csak L, O es A van (ADR 0059 Addendum 1)
    final hullTexts = tester
        .widgetList<Text>(find.byType(Text))
        .where((text) {
          return text.style?.fontFamily == YearbookStyle.hullFontFamily;
        })
        .map((text) => text.data);
    expect(hullTexts, ['LOLA']);
  });

  testWidgets('centers a slightly larger boat name on the title', (
    tester,
  ) async {
    // ACT
    await pumpButton(tester);

    // ASSERT: a sormagassag a betumeret (ADR 0059 Addendum 2)
    final nameRect = tester.getRect(boatName);
    final titleRect = tester.getRect(title);
    expect(nameRect.height, 30);
    expect(titleRect.height, 28);
    expect(nameRect.center.dy, titleRect.center.dy);
  });

  testWidgets('reads the boat name and the title as one label', (tester) async {
    // ACT
    await pumpButton(tester);

    // ASSERT
    expect(
      tester.getSemantics(find.byType(TextButton)),
      isSemantics(label: 'LOLA ÉVKÖNYV 2026\nLapozz bele', isButton: true),
    );
  });

  testWidgets('spans the content of the column', (tester) async {
    // ACT: a 880-as oszlop 200-nal kezdodik, a betet 20
    await pumpButton(tester);

    // ASSERT
    final rect = buttonRect(tester);
    expect(rect.left, 220);
    expect(rect.width, 840);
    expect(rect.height, YearbookButton.height);
  });

  testWidgets('keeps both labels inside a narrow window', (tester) async {
    // ACT
    await pumpButton(tester, width: 360);

    // ASSERT: a cim kisebb lesz, nem log ki es nem takar
    expect(tester.takeException(), isNull);
    final rect = buttonRect(tester);
    final action = tester.getRect(find.text('Lapozz bele'));
    expect(rect.width, 320);
    expect(tester.getRect(boatName).left, greaterThanOrEqualTo(rect.left));
    expect(tester.getRect(title).right, lessThan(action.left));
    expect(action.right, lessThan(rect.right));
  });
}

void _ignoreTab(String href) {}
