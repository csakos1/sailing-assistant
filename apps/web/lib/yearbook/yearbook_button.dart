import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foretack_web/app/new_tab_provider.dart';
import 'package:foretack_web/app/web_column.dart';
import 'package:foretack_web/app/web_layout.dart';
import 'package:foretack_web/l10n/web_localizations.dart';
import 'package:foretack_web/yearbook/yearbook_style.dart';

/// Az évkönyv címe ugyanazon az origón; a Caddy szolgálja ki (ADR 0059 D2).
const String yearbookPath = '/evkonyv/';

/// A hajó neve. Tulajdonnév, és a betűjében csak ez a három betű van
/// meg, ezért nem az ARB-ben áll.
const String _boatName = 'LOLA';

/// Az évkönyv gombja a napló AppBarja és évsávja között (ADR 0059 D5).
///
/// A tartalom teljes szélességében áll, az évkönyv színeivel és betűjével,
/// hogy kitűnjön az archívumból. A hajó neve a hajótest betűivel áll,
/// mint az évkönyv borítóján (Addendum 1). Új lapon nyit: az évkönyv
/// lapozása után az archívum a helyén marad, és nem kell újratölteni.
///
/// A sáv háttere az AppBaré és az évsávé, így a fejléc egybefüggő marad.
/// A `WebLocalizations.of(context)!` biztonságos: a `MaterialApp`
/// regisztrálja a delegátorokat.
class YearbookButton extends ConsumerWidget {
  /// Gomb az évkönyvhöz.
  const YearbookButton({super.key});

  /// A gomb magassága: az AppBar vezérlői (36 px) 6 px-es kerettel.
  static const double height = WebLayout.appBarControlHeight + 12;

  // A 64 px-es AppBar vezérlői alatt már van 14 px, ezért fent kisebb.
  static const EdgeInsets _bandInsets = EdgeInsets.fromLTRB(
    WebLayout.columnInset,
    4,
    WebLayout.columnInset,
    14,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = WebLocalizations.of(context)!;
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: WebColumn(
        child: Padding(
          padding: _bandInsets,
          child: TextButton(
            onPressed: () => ref.read(newTabProvider)(yearbookPath),
            style: _buttonStyle(),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  // Keskeny ablakban a cím kisebb lesz, nem vágódik le.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: _Title(title: l10n.yearbookTitleCaps),
                  ),
                ),
                _ActionLabel(label: l10n.yearbookOpen),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A magasság és a sűrűség rögzített, ahogy az AppBar gombjainál: a weben
  // a gombok alapból kompakt sűrűséget kapnak (ADR 0048 Addendum 5 L6).
  static ButtonStyle _buttonStyle() => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, height)),
    fixedSize: const WidgetStatePropertyAll(Size.fromHeight(height)),
    padding: const WidgetStatePropertyAll(EdgeInsets.fromLTRB(16, 0, 6, 0)),
    foregroundColor: const WidgetStatePropertyAll(YearbookStyle.onAccent),
    backgroundColor: const WidgetStatePropertyAll(YearbookStyle.accent),
    overlayColor: WidgetStateProperty.resolveWith(_overlayFor),
    elevation: const WidgetStatePropertyAll(0),
    visualDensity: VisualDensity.standard,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
  );

  // A billentyűzet-fókusz erősebb, mint a hover: egér nélkül ez az
  // egyetlen jelzés.
  static Color _overlayFor(Set<WidgetState> states) {
    if (states.contains(WidgetState.focused)) {
      return YearbookStyle.onAccent.withValues(alpha: 0.2);
    }
    final isHighlighted =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    return isHighlighted
        ? YearbookStyle.onAccent.withValues(alpha: 0.1)
        : Colors.transparent;
  }
}

/// A cím: a hajó neve a hajótest betűivel, mellette a [title].
///
/// Két külön szöveg, mert a név egy árnyalattal nagyobb: közös alapvonalon
/// csak fölfelé nőne, így viszont a két felirat közepe esik egybe (ADR 0059
/// Addendum 2). A képernyőolvasónak ez továbbra is egyetlen cím.
class _Title extends StatelessWidget {
  const _Title({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$_boatName $title',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(_boatName, style: YearbookStyle.boatName),
        // A szóköz a cím betűjéből jön, mintha egy szöveg volnának.
        Text(' $title', style: YearbookStyle.title),
      ],
    ),
  );
}

/// A gomb jobb szélén álló sötétkék doboz, mint az évkönyv borítóján.
class _ActionLabel extends StatelessWidget {
  const _ActionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: YearbookStyle.navy,
    child: SizedBox(
      height: WebLayout.appBarControlHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: YearbookStyle.action.copyWith(color: YearbookStyle.onNavy),
          ),
        ),
      ),
    ),
  );
}
