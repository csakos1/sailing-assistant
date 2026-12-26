import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Betolti az app valodi betuit a `FontManifest.json`-bol (ADR 0061 D12).
///
/// A tesztkornyezet betuje minden jelet 1 em szelesre rajzol, igy egy
/// telefon-szeles tesztben a feliratok joval hamarabb tulcsordulnak, mint
/// elesben. A keskeny nezet tesztjei ezert ezzel indulnak (`setUpAll`).
Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final manifest = await rootBundle.loadString('FontManifest.json');
  for (final entry in jsonDecode(manifest) as List<dynamic>) {
    final family = entry as Map<String, dynamic>;
    final loader = FontLoader(family['family'] as String);
    for (final font in family['fonts'] as List<dynamic>) {
      final asset = (font as Map<String, dynamic>)['asset'] as String;
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
