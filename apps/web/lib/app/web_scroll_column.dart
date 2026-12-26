import 'package:flutter/widgets.dart';
import 'package:foretack_web/app/web_column.dart';

/// Görgethető tartalom-oszlop az ablak teljes szélességében (ADR 0048
/// Addendum 5 L1).
///
/// A görgő eseménye a kurzor alatti görgethető widgethez jut. Ha a lista
/// csak az oszlop szélességét kapná, az oszlopon kívül az oldal nem
/// görgetne. Ezért a lista az ablak teljes szélességét kapja, és a
/// [children] egyenként áll a [WebColumn]-ban. A görgetősáv így az ablak
/// jobb szélén van, ahogy egy weboldalon megszokott.
///
/// A [header] elemei a lista tetején, vele együtt görögnek, de az ablak
/// teljes szélességét kapják: a saját hátterük így szélétől széléig ér.
///
/// A lista a látható részen túl is felépíti a gyerekeit
/// ([prebuiltExtent]), de csak a láthatókat rajzolja.
class WebScrollColumn extends StatelessWidget {
  /// Görgethető oszlop a [children] körül, fölötte a [header] elemeivel,
  /// alul [bottomPadding] térrel.
  const WebScrollColumn({
    required this.children,
    this.header = const [],
    this.bottomPadding = 0,
    super.key,
  });

  /// Ennyi képpontnyi tartalom épül fel előre a látható rész alatt és
  /// fölött (ADR 0062 D2).
  ///
  /// Egy szakasz, például a polár-táblázat, egyetlen gyerek. Ha görgetés
  /// közben épülne fel, egy képkocka alatt kellene elkészülnie, és a lap
  /// láthatóan megakadna. A részletező és a Statisztika telefonon is
  /// rövidebb ennél, így ott görgetés közben semmi nem épül.
  static const double prebuiltExtent = 4000;

  /// Az oszlop fölötti, teljes szélességű elemek, fentről lefelé.
  final List<Widget> header;

  /// Az oszlop tartalma, fentről lefelé.
  final List<Widget> children;

  /// A tér a lista alján, hogy az utolsó elem ne tapadjon az ablak
  /// aljához.
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => ListView(
    cacheExtent: prebuiltExtent,
    padding: EdgeInsets.only(bottom: bottomPadding),
    children: [
      ...header,
      for (final child in children) WebColumn(child: child),
    ],
  );
}
