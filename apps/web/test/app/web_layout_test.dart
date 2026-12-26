import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/app/web_layout.dart';

import '../support/phone_windows.dart';

// A telefonos nezet egyetlen szabalya (ADR 0061 D1).

void main() {
  Future<bool> isPhoneIn(WidgetTester tester, Size window) async {
    useWindow(tester, window);
    late bool isPhone;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          isPhone = WebLayout.isPhone(context);
          return const SizedBox.shrink();
        },
      ),
    );
    return isPhone;
  }

  for (final (window, expected) in const [
    (Size(599, 900), true),
    (Size(600, 900), false),
    // Egy elforditott telefon: szeles, de alacsony.
    (Size(915, 412), true),
    (Size(1280, 499), true),
    (Size(1280, 500), false),
  ]) {
    testWidgets('a $window window is a phone: $expected', (tester) async {
      expect(await isPhoneIn(tester, window), expected);
    });
  }
}
