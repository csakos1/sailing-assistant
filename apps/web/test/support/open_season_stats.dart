import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_web/api/archive_api_client.dart';
import 'package:foretack_web/app/api_providers.dart';
import 'package:foretack_web/app/foretack_web_app.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:race_archive_api/race_archive_api.dart';

import '../polar/polar_fixtures.dart';
import 'phone_windows.dart';
import 'signed_in_session.dart';

/// A teljes app, benne a naplobol megnyitott Statisztika.
///
/// A [races] a naplo versenyei. A [season] a 2026-os, a [seasons] az
/// evenkenti polar-valasz; alapbol a szerveren nincs polar, igy a
/// polar-szakasz szamai nem keverednek a tobbi szakaszeval.
Future<void> openSeasonStats(
  WidgetTester tester, {
  required List<RaceSummary> races,
  Future<http.Response> Function() season = polarUnavailableResponse,
  Future<http.Response> Function() seasons = polarUnavailableResponse,
  Size window = const Size(1280, 5000),
}) async {
  useWindow(tester, window);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        signedInSession(),
        archiveApiClientProvider.overrideWithValue(
          ArchiveApiClient(
            MockClient((request) {
              final path = request.url.path;
              if (path == racesPath) {
                return polarJson(encodeRaceSummaries(races));
              }
              if (path == polarSeasonsPath) return seasons();
              if (path == polarSeasonPath(2026)) return season();
              return polarUnavailableResponse();
            }),
            baseUri: Uri.parse('http://localhost/'),
          ),
        ),
      ],
      child: const ForetackWebApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Statisztika'));
  await tester.pumpAndSettle();
}
