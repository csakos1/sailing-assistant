import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Egy elgepelt vagy kimaradt fajlnal a bongeszo csendben ikon nelkul
// marad, es ezt semmi mas nem jelzi.

void main() {
  test('the web shell links only icons that exist', () {
    final shell = File('web/index.html').readAsStringSync();
    final iconLink = RegExp(
      '<link rel="(?:icon|apple-touch-icon)" href="([^"]+)"',
    );

    final hrefs = [
      for (final match in iconLink.allMatches(shell)) ?match.group(1),
    ];

    expect(hrefs, ['favicon.ico', 'favicon.svg', 'apple-touch-icon.png']);
    for (final href in hrefs) {
      expect(File('web/$href').existsSync(), isTrue, reason: href);
    }
  });
}
