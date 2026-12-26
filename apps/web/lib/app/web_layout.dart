import 'package:flutter/widgets.dart';

/// A web makettjének nem-token méretei (ADR 0047 Addendum 4 E3).
///
/// Egyetlen fogyasztójuk a web, ezért itt élnek, nem a `foretack_ui`-ban.
/// Ha egy érték közös widgetbe kerül, az a widget saját konstansa lesz.
///
/// Itt él a telefonos nézet egyetlen szabálya is ([isPhone]).
abstract final class WebLayout {
  /// Ennél keskenyebb ablakban telefonos a nézet (ADR 0061 D1).
  static const double phoneBelowWidth = 600;

  /// Ennél alacsonyabb ablakban is telefonos a nézet: egy elfordított
  /// telefon szélesebb 600 px-nél, de a széles nézet rögzített fejléce
  /// alig hagyna helyet a listának (ADR 0061 D1).
  static const double phoneBelowHeight = 500;

  /// Egy koppintható elem legkisebb magassága telefonon (ADR 0061 D11).
  static const double touchTargetHeight = 48;

  /// Telefonos nézet kell-e az ablakba (ADR 0061 D1). Az ablak mérete
  /// dönt, nem az eszköz fajtája.
  static bool isPhone(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width < phoneBelowWidth || size.height < phoneBelowHeight;
  }

  /// A tartalom-oszlop legnagyobb szélessége; keskenyebb ablakban kitölti.
  static const double columnMaxWidth = 880;

  /// Az AppBar magassága.
  static const double appBarHeight = 64;

  /// A tartalom bal és jobb betéte az oszlopon belül.
  static const double columnInset = 20;

  /// A hosszú szöveg (összefoglaló, űrlap) legnagyobb szélessége.
  static const double textMaxWidth = 640;

  /// A részletező térkép-kártyájának magassága a széles nézetben (E4:
  /// 880×560), telefonon a legnagyobb magassága.
  static const double mapHeight = 560;

  /// A térkép-kártya legkisebb magassága telefonon (ADR 0061 D8): egy
  /// elfordított telefonon az ablak fele már túl alacsony volna.
  static const double phoneMapMinHeight = 240;

  /// A részletező térkép-kártyájának magassága az ablakban. Telefonon az
  /// ablak fele, hogy a kártya mellett görgetni is maradjon hely (ADR 0061
  /// D8).
  static double mapHeightOf(BuildContext context) => isPhone(context)
      ? (MediaQuery.sizeOf(context).height / 2).clamp(
          phoneMapMinHeight,
          mapHeight,
        )
      : mapHeight;

  /// A `ForetackDialog` szélessége a weben (ADR 0047 E6, Addendum 1 G5).
  static const double dialogWidth = 480;

  /// A snackbar szélessége (G5, K17).
  static const double snackBarWidth = 480;

  /// A snackbar távolsága az ablak aljától (G5).
  static const double snackBarBottomGap = 24;

  /// A szerkesztő bal címke-oszlopa (G4).
  static const double editorLabelWidth = 132;

  /// A szerkesztő mezőinek és szegmens-celláinak magassága (G4).
  static const double editorFieldHeight = 54;

  /// A helyezés- és a mezőny-mező szélessége (G4, E7).
  static const double placingFieldWidth = 104;

  /// A dátummező szélessége (G4).
  static const double dateFieldWidth = 144;

  /// Az időmező szélessége (G4).
  static const double timeFieldWidth = 120;

  /// A szélirány lenyíló listájának szélessége (K12).
  static const double windPointFieldWidth = 200;

  /// A szerkesztő ragadós Mentés gombjának magassága (E7).
  static const double saveButtonHeight = 58;

  /// A táblázat legnagyobb szélessége; afölött középre zárva (G2).
  static const double tableMaxWidth = 1600;

  /// A táblázat távolsága az ablak két szélétől (G2).
  static const double tableInset = 20;

  /// A táblázat csoportsorának magassága (G2).
  static const double tableGroupRowHeight = 30;

  /// A táblázat oszlopfejlécének magassága (G2).
  static const double tableHeaderRowHeight = 40;

  /// A táblázat évsorának magassága (G2).
  static const double tableYearRowHeight = 36;

  /// A táblázat egy versenysorának magassága (G2).
  static const double tableRowHeight = 40;

  /// A cellák vízszintes betéte (G2: 0 10 px).
  static const double tableCellInset = 10;

  /// A helyezés-cella számának jobbra zárt helye (G2).
  static const double tablePlaceWidth = 26;

  /// A helyezés-cella perjeles mezőnyének helye (G2).
  static const double tableFleetWidth = 34;

  /// A vízszintes görgetősáv vastagsága (G2).
  static const double tableScrollbarThickness = 8;

  /// A dobogó talapzatának vastagsága a táblázatban (G6).
  static const double tablePodiumThickness = 2;

  /// Az AppBar vezérlőinek közös magassága: a nézet-váltó és a gombok
  /// (Addendum 5 L6).
  static const double appBarControlHeight = 36;
}
