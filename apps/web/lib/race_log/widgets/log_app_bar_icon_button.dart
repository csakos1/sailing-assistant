import 'package:flutter/material.dart';
import 'package:foretack_web/app/web_layout.dart';

/// A napló AppBarjának ikon-gombja: a fiók-menüé keskeny ablakban (ADR
/// 0051 Addendum 1 H4), és telefonon a ⋮ menüé (ADR 0061 D3).
///
/// A többi vezérlővel egy magas (ADR 0048 Addendum 5 L6). Telefonon a
/// képe ugyanekkora, de a koppintható területe 48 px (ADR 0061 D11).
class LogAppBarIconButton extends StatelessWidget {
  /// Gomb az [icon] ikonnal, a [tooltip] felirattal.
  const LogAppBarIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  /// A tooltip és az akadálymentes címke.
  final String tooltip;

  /// Az ikon.
  final IconData icon;

  /// A kattintás.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    icon: Icon(icon),
    color: Theme.of(context).colorScheme.onSurface,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(WebLayout.appBarControlHeight),
      minimumSize: Size.zero,
      padding: const EdgeInsets.all(6),
      tapTargetSize: WebLayout.isPhone(context)
          ? MaterialTapTargetSize.padded
          : MaterialTapTargetSize.shrinkWrap,
    ),
    onPressed: onPressed,
  );
}
