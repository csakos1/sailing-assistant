import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/api/archive_api_client.dart';
import 'package:foretack_web/app/api_providers.dart';
import 'package:foretack_web/app/file_download_provider.dart';
import 'package:foretack_web/app/foretack_web_app.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:race_archive_api/race_archive_api.dart';

import 'phone_windows.dart';
import 'sample_summaries.dart';
import 'signed_in_session.dart';

/// A teljes webes app a naploval, [window] meretu ablakban, [role]
/// szereppel belepve; a [races] a szerver valasza.
Future<void> pumpLog(
  WidgetTester tester, {
  required Size window,
  UserRole role = UserRole.owner,
  List<RaceSummary>? races,
  FileDownloader download = _ignoreDownload,
}) async {
  useWindow(tester, window);
  final summaries = races ?? sixSeasons();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        signedInSession(role: role),
        archiveApiClientProvider.overrideWithValue(
          ArchiveApiClient(
            MockClient(
              (_) async => http.Response(
                jsonEncode(encodeRaceSummaries(summaries)),
                200,
              ),
            ),
            baseUri: Uri.parse('http://localhost/'),
          ),
        ),
        fileDownloadProvider.overrideWithValue(download),
      ],
      child: const ForetackWebApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Hat szezon, mint az eles archivumban: 2026-ban tizenket verseny,
/// 2021-tol 2025-ig egy-egy.
List<RaceSummary> sixSeasons() => [
  for (var day = 1; day <= 12; day++)
    telemetrySummary('nap$day', start: DateTime(2026, 8, day, 11)),
  for (var year = 2021; year < 2026; year++)
    manualSummary('kekszalag$year', date: '$year-07-25'),
];

void _ignoreDownload(String path) {}
