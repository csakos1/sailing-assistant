import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/yearbook/yearbook_font_license.dart';
import 'package:foretack_web/yearbook/yearbook_style.dart';

// Egy elgepelt csaladnev csendben a tema betujere esne vissza, es ezt a
// widget-tesztek nem latjak (a phone font_manifest_test-jenek mintaja).

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
      containsAll([YearbookStyle.fontFamily, YearbookStyle.hullFontFamily]),
    );
  });

  test('the yearbook font brings its licence text', () async {
    registerYearbookFontLicense();

    final entries = await LicenseRegistry.licenses.toList();

    expect(entries.single.packages, ['Saira']);
    expect(entries.single.paragraphs, isNotEmpty);
  });
}
