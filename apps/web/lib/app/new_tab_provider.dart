import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foretack_web/app/platform/new_tab.dart';

/// Egy oldal megnyitása új böngészőlapon a megadott címről.
typedef NewTabOpener = void Function(String href);

/// A böngésző új lapja (ADR 0059 D5); a tesztek felülírják, hogy a kért
/// címet lássák.
final Provider<NewTabOpener> newTabProvider = Provider<NewTabOpener>(
  (ref) => openNewTab,
);
