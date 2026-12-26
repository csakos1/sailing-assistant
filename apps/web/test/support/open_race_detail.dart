import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foretack_ui/foretack_ui.dart';
import 'package:foretack_web/api/archive_api_client.dart';
import 'package:foretack_web/app/api_providers.dart';
import 'package:foretack_web/app/foretack_web_app.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:race_archive_api/race_archive_api.dart';

import '../polar/polar_fixtures.dart';
import 'phone_windows.dart';
import 'signed_in_session.dart';

/// A teljes app, benne a naplobol megnyitott reszletezo.
///
/// A naplo egyetlen sora a [listed]; a [detail] es a [polar] a szerver
/// valasza. Az alap ablak szandekosan magas: a lista lustan epit, a terkep
/// alatti blokkok egy atlagos ablakban meg sem epulnenek.
Future<void> openRaceDetail(
  WidgetTester tester, {
  required RaceSummary listed,
  required Future<http.Response> Function() detail,
  Future<http.Response> Function() polar = polarUnavailableResponse,
  Size window = const Size(1280, 3000),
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
                return polarJson(encodeRaceSummaries([listed]));
              }
              return path == racePolarPath(listed.id) ? polar() : detail();
            }),
            baseUri: Uri.parse('http://localhost/'),
          ),
        ),
      ],
      child: const ForetackWebApp(),
    ),
  );
  await tester.pumpAndSettle();
  // Egy elforditott telefonon a naplo sora a hajtas alatt van.
  await tester.ensureVisible(find.byType(RaceLogRow));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(RaceLogRow));
  await tester.pumpAndSettle();
}
