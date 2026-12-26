import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/auth/sign_in/qr_code_image.dart';

import '../support/app_fonts.dart';
import '../support/phone_windows.dart';
import 'fake_auth_server.dart';

// A belepo oldal telefonon (ADR 0061 D7): a jelszo felul, a QR egy link
// mogott.

void main() {
  setUpAll(loadAppFonts);

  const portrait = Size(412, 915);

  for (final window in phoneWindows) {
    testWidgets('offers the password first in a $window window', (
      tester,
    ) async {
      // ARRANGE
      final server = FakeAuthServer();

      // ACT
      await server.pumpApp(tester, window: window);

      // ASSERT
      expect(find.text('JELSZÓ'), findsOneWidget);
      expect(find.text('VAGY JELSZÓVAL'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(QrCodeImage), findsNothing);
      expect(
        tester.getTopLeft(find.text('Belépés QR-kóddal')).dy,
        greaterThan(tester.getBottomLeft(find.byType(TextField)).dy),
      );
    });
  }

  testWidgets('asks for a QR ticket only after the link is tapped', (
    tester,
  ) async {
    // ARRANGE
    final server = FakeAuthServer();
    await server.pumpApp(tester, window: portrait);
    expect(server.openedRequests, 0);

    // ACT
    await tester.tap(find.text('Belépés QR-kóddal'));
    await flush(tester);

    // ASSERT: a link helyen, a mezo alatt
    expect(server.openedRequests, 1);
    expect(find.text('Belépés QR-kóddal'), findsNothing);
    expect(
      tester.getTopLeft(find.byType(QrCodeImage)).dy,
      greaterThan(tester.getBottomLeft(find.byType(TextField)).dy),
    );
  });

  testWidgets('keeps the typed password when the window grows', (
    tester,
  ) async {
    // ARRANGE
    final server = FakeAuthServer();
    await server.pumpApp(tester, window: portrait);
    await tester.enterText(find.byType(TextField), 'proba-kozos-jelszo');

    // ACT
    tester.view.physicalSize = const Size(1280, 1000);
    await flush(tester);

    // ASSERT
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(find.byType(QrCodeImage), findsOneWidget);
    expect(field.controller?.text, 'proba-kozos-jelszo');
  });
}
