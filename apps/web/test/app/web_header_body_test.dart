import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/app/web_header_body.dart';

import '../support/phone_windows.dart';

// A naplo es a Statisztika vaza: a szeles nezet fejlece all, a telefonose
// a tartalommal gorog (ADR 0061 D5).

void main() {
  Future<void> pumpScrolledBody(WidgetTester tester, Size window) async {
    useWindow(tester, window);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WebHeaderBody(
            header: const [SizedBox(height: 100, child: Text('header'))],
            children: [
              for (var index = 0; index < 60; index++)
                SizedBox(height: 40, child: Text('row $index')),
            ],
          ),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the header in a wide window', (tester) async {
    await pumpScrolledBody(tester, const Size(1280, 900));

    expect(tester.getTopLeft(find.text('header')).dy, 0);
    expect(find.text('row 0'), findsNothing);
  });

  testWidgets('scrolls the header away on a phone', (tester) async {
    await pumpScrolledBody(tester, const Size(412, 915));

    expect(find.text('header'), findsNothing);
    expect(find.text('row 0'), findsNothing);
  });
}
