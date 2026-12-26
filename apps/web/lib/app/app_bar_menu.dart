import 'package:flutter/material.dart';
import 'package:foretack_ui/foretack_ui.dart';
import 'package:foretack_web/app/web_layout.dart';

/// Az AppBar lenyíló menüinek közös szélessége (17f).
const double appBarMenuWidth = 240;

/// Az AppBar lenyíló menüinek közös doboza (17f): szögletes, keretes, a
/// gomb alatt 4 px-szel. A név-menü és a napló ⋮ menüje használja.
MenuStyle appBarMenuStyle(ColorScheme scheme) => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
  side: WidgetStatePropertyAll(BorderSide(color: scheme.outline)),
  shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
  elevation: const WidgetStatePropertyAll(0),
  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
  minimumSize: const WidgetStatePropertyAll(Size(appBarMenuWidth, 0)),
  maximumSize: const WidgetStatePropertyAll(
    Size(appBarMenuWidth, double.infinity),
  ),
);

/// Az AppBar lenyíló menüinek eltolása a gombjuktól.
///
/// Telefonon a menü jobb széle a gombéhoz igazodik; balra zárva nem férne
/// el, és a képernyő szélére tapadna.
Offset appBarMenuOffset(BuildContext context) => Offset(
  WebLayout.isPhone(context)
      ? WebLayout.touchTargetHeight - appBarMenuWidth
      : 0,
  4,
);

/// Kinyitja vagy becsukja a [controller] menüjét.
void toggleAppBarMenu(MenuController controller) =>
    controller.isOpen ? controller.close() : controller.open();

/// Az AppBar lenyíló menüinek egy sora ikonnal és felirattal (17f).
class AppBarMenuItem extends StatelessWidget {
  /// Sor a [label] felirattal és az [icon] ikonnal.
  const AppBarMenuItem({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  /// A felirat.
  final String label;

  /// Az ikon.
  final IconData icon;

  /// A koppintás. A menü bezárása után fut, ezért ne ennek a sornak a
  /// `BuildContext`-jét használja, hanem a menüt nyitó widgetét.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MenuItemButton(
      leadingIcon: Icon(icon, size: 18, color: scheme.onSurfaceVariant),
      style: MenuItemButton.styleFrom(
        minimumSize: const Size(
          appBarMenuWidth,
          WebLayout.touchTargetHeight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        foregroundColor: scheme.onSurface,
        textStyle: supportTextStyle,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
