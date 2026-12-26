import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A telefonos nezet probaablakai (ADR 0061 D12): egy kicsi es egy
/// atlagos androidos telefon, egy nagy iPhone, es egy elforditott telefon.
const phoneWindows = <Size>[
  Size(360, 740),
  Size(412, 915),
  Size(440, 956),
  Size(915, 412),
];

/// A tesztablak [size] meretu lesz; a teszt vegen visszaall.
void useWindow(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
