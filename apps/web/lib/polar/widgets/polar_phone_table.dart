import 'package:flutter/material.dart';
import 'package:foretack_ui/foretack_ui.dart';
import 'package:foretack_web/app/web_layout.dart';
import 'package:foretack_web/l10n/web_localizations.dart';
import 'package:foretack_web/polar/polar_formatters.dart';
import 'package:foretack_web/polar/widgets/polar_table_line.dart';
import 'package:foretack_web/race_log/table/cells/table_cell_styles.dart';
import 'package:race_archive_api/race_archive_api.dart';

/// A polár-táblázat telefonon (ADR 0061 D10, Addendum 5).
///
/// Soronként két sor: felül a rang, a verseny neve és a dátum, alul az
/// átlag, a medián és a „90% felett". A fejléc ugyanezt a rácsot kapja,
/// így minden szám a saját címe alatt áll. A többi mutató a verseny
/// részletezőjén van.
///
/// A `WebLocalizations.of(context)!` és a `TextTones` biztonságos: a
/// `MaterialApp` és a `foretackTheme` regisztrálja őket.
class PolarPhoneTable extends StatelessWidget {
  /// Táblázat a [lines] soraival és a [totals] összesítő soraival.
  const PolarPhoneTable({
    required this.lines,
    required this.totals,
    required this.isYearTable,
    super.key,
  });

  /// A verseny- vagy évsorok, fentről lefelé.
  final List<PolarTableLine> lines;

  /// Az összesítő sorok a vonal alatt.
  final List<PolarTableLine> totals;

  /// Igaz az „Összes év" nézetben: a vezető oszlop az ÉV.
  final bool isYearTable;

  @override
  Widget build(BuildContext context) {
    final indent = isYearTable ? _yearWidth : _rankWidth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(isYearTable: isYearTable, indent: indent),
        for (final line in lines) _LineView(line: line, indent: indent),
        if (totals.isNotEmpty) ...[
          SizedBox(
            height: 1,
            child: ColoredBox(color: Theme.of(context).colorScheme.outline),
          ),
          for (final line in totals) _LineView(line: line, indent: indent),
        ],
      ],
    );
  }
}

// A vezető oszlop: a „RANG" felirat, illetve a 16 px-es évszám szélessége.
const double _rankWidth = 40;
const double _yearWidth = 72;

class _Header extends StatelessWidget {
  const _Header({required this.isYearTable, required this.indent});

  final bool isYearTable;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final l10n = WebLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = _headerStyle.copyWith(
      color: theme.extension<TextTones>()!.low,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          WebLayout.columnInset,
          0,
          WebLayout.columnInset,
          10,
        ),
        child: _TwoRows(
          indent: indent,
          lead: isYearTable
              ? Text(l10n.polarColumnYearCaps, style: style)
              : Tooltip(
                  message: l10n.polarRankTooltip,
                  child: Text(l10n.polarColumnRankCaps, style: style),
                ),
          title: Text(
            l10n.polarColumnRaceCaps,
            style: style.copyWith(color: scheme.onSurface),
          ),
          trailing: isYearTable
              ? null
              : Text(l10n.polarColumnDateCaps, style: style),
          cells: [
            Text('${l10n.polarColumnAverageCaps} %', style: style),
            Text('${l10n.polarColumnMedianCaps} %', style: style),
            Text(l10n.polarDetailAbove90Caps, style: style),
          ],
        ),
      ),
    );
  }
}

class _LineView extends StatelessWidget {
  const _LineView({required this.line, required this.indent});

  final PolarTableLine line;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final low = theme.extension<TextTones>()!.low;
    final body = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: WebLayout.columnInset,
        vertical: 12,
      ),
      child: _TwoRows(
        indent: indent,
        lead: _lead(scheme, low),
        title: Text(
          [line.title, ?line.titleSuffix].join(' '),
          style: _nameStyle.copyWith(
            color: line.isMuted ? low : scheme.onSurface,
            fontWeight: line.kind == PolarLineKind.raceAverage
                ? FontWeight.w400
                : null,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: _date(context, low),
        cells: _cells(scheme, low),
      ),
    );
    final onTap = line.onTap;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }

  // Az összesítőknek nincs vezető oszlopa: a hosszabb nevük a bal szélen
  // kezdődik, a számaik a többi sor oszlopaiban maradnak.
  Widget? _lead(ColorScheme scheme, Color low) => switch (line.kind) {
    PolarLineKind.race => Text(
      line.lead ?? '',
      style: tableNumberStyle.copyWith(color: low),
    ),
    PolarLineKind.year => Text(
      line.lead ?? '',
      style: _yearStyle.copyWith(color: scheme.onSurface),
    ),
    PolarLineKind.raceAverage || PolarLineKind.timeWeighted => null,
  };

  Widget? _date(BuildContext context, Color low) {
    final date = line.date;
    if (date == null) return null;
    final text = Text(
      line.isApproximate ? '≈ $date' : date,
      style: _dateStyle.copyWith(color: low),
    );
    if (!line.isApproximate) return text;
    return Tooltip(
      message: WebLocalizations.of(context)!.polarApproximateTooltip,
      child: text,
    );
  }

  // Mutatók nélkül a számok helyén az ok áll („kevés adat"). Ha az sincs,
  // a hiányjelek mutatják, hogy itt számoknak kellene lenniük.
  List<Widget> _cells(ColorScheme scheme, Color low) {
    final stats = line.stats;
    final reason = line.subtitle;
    if (stats == null && reason != null) {
      return [Text(reason, style: supportTextStyle.copyWith(color: low))];
    }
    Widget number(String? text, Color color, {FontWeight? weight}) => Text(
      text ?? missingValueLabel,
      style: _numberStyle.copyWith(
        color: text == null ? low : color,
        fontWeight: weight,
      ),
    );
    return [
      number(
        _format(stats, (stats) => formatPolarPct(stats.avgPct)),
        scheme.onSurface,
        weight: FontWeight.w700,
      ),
      number(
        _format(stats, (stats) => formatPolarPct(stats.medianPct)),
        scheme.onSurface,
      ),
      number(
        _format(stats, (stats) => formatPolarShare(stats.shareAtLeast90)),
        scheme.onSurfaceVariant,
      ),
    ];
  }

  static String? _format(
    PolarStats? stats,
    String Function(PolarStats stats) format,
  ) => stats == null ? null : format(stats);
}

/// A fejléc és a sorok közös rácsa: felül a vezető szöveg, a név és a
/// dátum, alul az egyforma széles cellák, a név vonalától.
class _TwoRows extends StatelessWidget {
  const _TwoRows({
    required this.indent,
    required this.lead,
    required this.title,
    required this.trailing,
    required this.cells,
  });

  final double indent;
  final Widget? lead;
  final Widget title;
  final Widget? trailing;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          if (lead case final lead?) SizedBox(width: indent, child: lead),
          Expanded(child: title),
          if (trailing case final trailing?) ...[
            const SizedBox(width: 12),
            trailing,
          ],
        ],
      ),
      const SizedBox(height: 8),
      Padding(
        padding: EdgeInsets.only(left: indent),
        child: Row(
          children: [for (final cell in cells) Expanded(child: cell)],
        ),
      ),
    ],
  );
}

// A fejléc verzál felirata, mint a széles táblázaté (16a).
final TextStyle _headerStyle = sectionLabelStyle.copyWith(
  fontSize: 10,
  letterSpacing: 1.2,
  height: 1.35,
);

final TextStyle _nameStyle = supportTextStyle.copyWith(
  fontSize: 15,
  fontWeight: FontWeight.w600,
  letterSpacing: 0,
);

final TextStyle _yearStyle = numeralMicroStyle.copyWith(
  fontSize: 16,
  fontWeight: FontWeight.w700,
);

final TextStyle _numberStyle = tableNumberStyle.copyWith(fontSize: 15);

final TextStyle _dateStyle = tableNumberStyle.copyWith(fontSize: 12);
