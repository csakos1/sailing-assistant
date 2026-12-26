import 'package:flutter/widgets.dart';
import 'package:foretack_web/app/web_layout.dart';
import 'package:foretack_web/app/web_scroll_column.dart';

/// Egy képernyő törzse fejléccel és görgethető tartalommal: a napló és a
/// Statisztika váza.
///
/// A széles nézetben a [header] fix, és csak alatta görög a tartalom (ADR
/// 0048 Addendum 5 L1). Telefonon együtt görögnek, különben a fejléc a
/// képernyő harmadát elvenné (ADR 0061 D5).
class WebHeaderBody extends StatelessWidget {
  /// Törzs a [header] elemeivel és a [children] tartalommal.
  const WebHeaderBody({
    required this.header,
    required this.children,
    super.key,
  });

  // Hogy az utolsó sor ne tapadjon az ablak aljához.
  static const double _bottomPadding = 56;

  /// A fejléc elemei fentről lefelé, az ablak teljes szélességében.
  final List<Widget> header;

  /// A tartalom elemei fentről lefelé, az oszlopban.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => WebLayout.isPhone(context)
      ? WebScrollColumn(
          header: header,
          bottomPadding: _bottomPadding,
          children: children,
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...header,
            Expanded(
              child: WebScrollColumn(
                bottomPadding: _bottomPadding,
                children: children,
              ),
            ),
          ],
        );
}
