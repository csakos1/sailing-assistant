import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:foretack_ui/foretack_ui.dart';
import 'package:foretack_web/app/web_layout.dart';

/// Stat-csík, amely telefonon több sorba törik (ADR 0061 D8).
///
/// A széles nézetben egyetlen [RaceLogStatsStrip]. Telefonon soronként
/// legfeljebb [phoneCellsPerRow] cella áll, soronként egy csíkban, így egy
/// csonka utolsó sor cellái is kitöltik a szélességet. A közös csík a
/// telefonos appé is, ezért a tördelés itt van, nem benne.
class StatsStripRows extends StatelessWidget {
  /// Csík a [cells] cellákkal.
  const StatsStripRows({
    required this.cells,
    required this.phoneCellsPerRow,
    super.key,
  }) : assert(phoneCellsPerRow > 0, 'Egy sorban legalább egy cella áll.');

  /// A megjelenített cellák, balról jobbra, majd lefelé.
  final List<RaceLogStatCell> cells;

  /// Ennyi cella fér egymás mellé telefonon.
  final int phoneCellsPerRow;

  @override
  Widget build(BuildContext context) {
    final perRow = WebLayout.isPhone(context) ? phoneCellsPerRow : cells.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var start = 0; start < cells.length; start += perRow)
          RaceLogStatsStrip(
            cells: cells.sublist(start, min(start + perRow, cells.length)),
          ),
      ],
    );
  }
}
