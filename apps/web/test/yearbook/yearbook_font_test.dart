import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/yearbook/yearbook_font_license.dart';
import 'package:foretack_web/yearbook/yearbook_style.dart';

import '../support/app_fonts.dart';

// Egy elgepelt csaladnev csendben a tema betujere esne vissza, es ezt a
// widget-tesztek nem latjak (a phone font_manifest_test-jenek mintaja).

void main() {
  setUpAll(loadAppFonts);

  // A registry globalis, ezert minden eset tiszta lappal indul.
  setUp(LicenseRegistry.reset);

  test('the yearbook fonts are bundled into the app', () async {
    final manifest = await rootBundle.loadString('FontManifest.json');
    final entries = jsonDecode(manifest) as List<dynamic>;
    final families = {
      for (final entry in entries)
        (entry as Map<String, dynamic>)['family'] as String,
    };

    expect(
      families,
      containsAll([
        YearbookStyle.fontFamily,
        YearbookStyle.condensedFontFamily,
        YearbookStyle.hullFontFamily,
      ]),
    );
  });

  test('the title is drawn with the condensed cut', () {
    // ARRANGE: ugyanaz a stilus a normal szelessegu Sairaval
    double widthOf(TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: 'ÉVKÖNYV 2026', style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      addTearDown(painter.dispose);
      return painter.width;
    }

    // ACT
    final condensed = widthOf(YearbookStyle.title);
    final normal = widthOf(
      YearbookStyle.title.copyWith(fontFamily: YearbookStyle.fontFamily),
    );

    // ASSERT: egy csaladban a SemiBold nyerne, es a ket szelesseg egyezne
    // (ADR 0059 Addendum 2)
    expect(condensed, lessThan(normal * 0.9));
  });

  test('the yearbook font brings its licence text', () async {
    registerYearbookFontLicense();

    final entries = await LicenseRegistry.licenses.toList();

    expect(entries.single.packages, ['Saira']);
    expect(entries.single.paragraphs, isNotEmpty);
  });
}
