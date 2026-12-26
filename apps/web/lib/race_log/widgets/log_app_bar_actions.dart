import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foretack_web/app/app_bar_menu.dart';
import 'package:foretack_web/app/file_download_provider.dart';
import 'package:foretack_web/app/web_layout.dart';
import 'package:foretack_web/auth/account_menu.dart';
import 'package:foretack_web/auth/session_provider.dart';
import 'package:foretack_web/l10n/web_localizations.dart';
import 'package:foretack_web/race_edit/manual_race_editor_screen.dart';
import 'package:foretack_web/race_import/import_dialog.dart';
import 'package:foretack_web/race_log/widgets/log_app_bar_button.dart';
import 'package:foretack_web/race_log/widgets/log_app_bar_icon_button.dart';
import 'package:foretack_web/season_stats/season_stats_screen.dart';
import 'package:race_archive_api/race_archive_api.dart';

/// A napló AppBarjának gombjai a cím után.
///
/// A széles nézetben mindegyik gomb feliratos (19d, ADR 0048 Addendum 8).
/// Telefonon a Statisztika és a fiók ikonja marad, a tulajdonos többi
/// gombja a ⋮ menübe kerül (ADR 0061 D3, Addendum 1).
///
/// A módosítás belépési pontjai csak a tulajdonosé (ADR 0051 Addendum 7
/// P7); a szerver a `crew` kéréseit amúgy is elutasítja.
///
/// A `WebLocalizations.of(context)!` biztonságos: a `MaterialApp`
/// regisztrálja a delegátorokat.
class LogAppBarActions extends ConsumerWidget {
  /// Gombsor; üres naplóban ([isLogEmpty]) a Feltöltés a fő akció.
  const LogAppBarActions({required this.isLogEmpty, super.key});

  /// Üres-e a napló.
  final bool isLogEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = WebLocalizations.of(context)!;
    final isOwner = ref.watch(isOwnerProvider);
    // A böngésző tölti le; a hibát a letöltés-sávja jelzi (ADR 0050
    // Addendum 3 G2).
    void startExport() => ref.read(fileDownloadProvider)(exportPath);
    void openNewRace() => _open(context, const ManualRaceEditorScreen());
    void openImport() => unawaited(showImportDialog(context));
    final statistics = LogAppBarButton(
      label: l10n.logStatistics,
      icon: Icons.bar_chart,
      onPressed: () => _open(context, const SeasonStatsScreen()),
    );

    if (WebLayout.isPhone(context)) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          statistics,
          const AccountMenu(),
          if (isOwner)
            MenuAnchor(
              alignmentOffset: appBarMenuOffset(context),
              style: appBarMenuStyle(Theme.of(context).colorScheme),
              menuChildren: [
                AppBarMenuItem(
                  label: l10n.logExport,
                  icon: Icons.download_outlined,
                  onPressed: startExport,
                ),
                AppBarMenuItem(
                  label: l10n.logNewRace,
                  icon: Icons.add,
                  onPressed: openNewRace,
                ),
                AppBarMenuItem(
                  label: l10n.logUpload,
                  icon: Icons.upload,
                  onPressed: openImport,
                ),
              ],
              builder: (_, controller, _) => LogAppBarIconButton(
                tooltip: l10n.logMoreActions,
                icon: Icons.more_vert,
                onPressed: () => toggleAppBarMenu(controller),
              ),
            ),
        ],
      );
    }

    // 19d (ADR 0048 Addendum 8): egy gombcsalád, csoporton belül 8,
    // csoportok között 16 px. A nézetváltó az évsávban áll.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        statistics,
        if (isOwner) ...[
          const SizedBox(width: 8),
          LogAppBarButton(
            label: l10n.logExport,
            icon: Icons.download_outlined,
            onPressed: startExport,
          ),
          const SizedBox(width: 8),
          LogAppBarButton(
            label: l10n.logNewRace,
            icon: Icons.add,
            onPressed: openNewRace,
          ),
          const SizedBox(width: 16),
          // Üres naplóban kitöltött, mert ott ez a fő akció (13b).
          TextButton.icon(
            onPressed: openImport,
            icon: const Icon(Icons.upload),
            label: Text(l10n.logUpload),
            style: logAppBarUploadStyle(
              Theme.of(context).colorScheme,
              isFilled: isLogEmpty,
            ),
          ),
        ],
        const SizedBox(width: 16),
        // A jobb szélső elem az oszlop jobb szélétől 12 px-re áll; a
        // `WebAppBar` 8 px-et már ad.
        const Padding(
          padding: EdgeInsets.only(right: 4),
          child: AccountMenu(),
        ),
      ],
    );
  }

  static void _open(BuildContext context, Widget screen) => unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    ),
  );
}
