import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_ui/foretack_ui.dart';
import 'package:foretack_web/app/localization_delegates.dart';
import 'package:foretack_web/app/new_tab_provider.dart';
import 'package:foretack_web/l10n/web_localizations.dart';
import 'package:foretack_web/yearbook/yearbook_button.dart';
import 'package:foretack_web/yearbook/yearbook_style.dart';

// Az evkonyv gombja onmagaban (ADR 0059 D5); a helyet a naplon a
// race_log_screen_test nezi.

void main() {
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
    await tester.tap(find.text('LOLA ÉVKÖNYV 2026'));
    await tester.pump();

    // ASSERT: az archivum cookie-ja csak ugyanazon az origon megy at
    expect(opened, ['/evkonyv/']);
  });

  testWidgets('sets only the boat name in the hull lettering', (tester) async {
    // ACT
    await pumpButton(tester);

    // ASSERT: a hajo betujeben csak L, O es A van (ADR 0059 Addendum 1)
    final title = tester.widget<Text>(find.text('LOLA ÉVKÖNYV 2026'));
    final hullTexts = <String>[];
    title.textSpan!.visitChildren((span) {
      if (span is TextSpan &&
          span.style?.fontFamily == YearbookStyle.hullFontFamily) {
        hullTexts.add(span.text!);
      }
      return true;
    });
    expect(hullTexts, ['LOLA']);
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
    final title = tester.getRect(find.text('LOLA ÉVKÖNYV 2026'));
    final action = tester.getRect(find.text('Lapozz bele'));
    expect(rect.width, 320);
    expect(title.left, greaterThanOrEqualTo(rect.left));
    expect(title.right, lessThan(action.left));
    expect(action.right, lessThan(rect.right));
  });
}

void _ignoreTab(String href) {}
