import 'package:flutter/painting.dart';

/// Az évkönyv arculata az archívumban (ADR 0059 D5).
///
/// Szándékosan nem a Foretack tokenjei: a gomb az évkönyvet idézi, hogy
/// kitűnjön az archívum felületéből. Az értékek az évkönyv
/// `kozos/kozos.css`-éből jönnek (`--hot`, `--night`, `--navy`), a betű az
/// ottani Saira, a hajó neve pedig a hajótest betűivel áll, mint a
/// borítón. Egyetlen fogyasztójuk az évkönyv gombja, ezért itt élnek,
/// nem a `foretack_ui`-ban.
abstract final class YearbookStyle {
  /// A Saira családneve; a `pubspec.yaml` ezen a néven deklarálja.
  static const String fontFamily = 'Saira';

  /// A Saira keskeny (75%-os) vágása. Külön család, mert egy családon
  /// belül a szélesség erősebb a vastagságnál, és a cím a normál
  /// szélességű betűvel jelenne meg (ADR 0059 Addendum 2).
  static const String condensedFontFamily = 'Saira Condensed';

  /// A hajótest feliratának betűje; csak L, O és A van benne (ADR 0059
  /// Addendum 1).
  static const String hullFontFamily = 'LolaHull';

  /// A gomb háttere: az évkönyv narancsa (`--hot`).
  static const Color accent = Color(0xFFFFB36B);

  /// A felirat a narancson (`--night`).
  static const Color onAccent = Color(0xFF0B1A24);

  /// A belső doboz háttere (`--navy`).
  static const Color navy = Color(0xFF0E2A3F);

  /// A felirat a sötétkék dobozon.
  static const Color onNavy = Color(0xFFFFFFFF);

  /// A hajó neve a cím előtt, egy árnyalattal nagyobb a [title]-nél (ADR
  /// 0059 Addendum 2).
  ///
  /// A betűközök a hajón mértek, és a betűben vannak: ritkítás nem kell.
  static const TextStyle boatName = TextStyle(
    fontFamily: hullFontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w900,
    letterSpacing: 0,
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A cím: a borító verzál, ritkított felirata.
  ///
  /// Az egyenletes `leadingDistribution` teszi a verzált a sor közepére: a
  /// Saira felső betűszára jóval nagyobb az alsónál.
  static const TextStyle title = TextStyle(
    fontFamily: condensedFontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.7,
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A belső doboz felirata, mint az évkönyv gombjain.
  static const TextStyle action = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
