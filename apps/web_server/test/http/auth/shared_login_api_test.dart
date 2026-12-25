import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:race_archive_api/race_archive_api.dart';
import 'package:test/test.dart';
import 'package:web_server/src/auth/shared_account_service.dart';
import 'package:web_server/src/http/auth/auth_cookies.dart';

import 'auth_harness.dart';
import 'test_phone.dart';

// A csapat kozos jelszava a weben (ADR 0060): egy fiok, csak olvas, a
// belepesei a tulajdonos listajaban latszanak, de nem riasztanak.

const String _sharedPassword = 'proba-kozos-jelszo';
const String _ownerPassword = 'proba-sajat-jelszo';
const String _elsewhere = '192.0.2.44';

void main() {
  late AuthHarness harness;
  late TestPhone owner;
  late EnrollmentResult enrollment;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    harness = AuthHarness(
      locations: const {browserIp: (country: 'HU', city: 'Budapest')},
    );
    owner = TestPhone.first();
    enrollment = await harness.enroll(owner);
    await harness.setSharedPassword(_sharedPassword);
  });

  tearDown(() => harness.close());

  Future<String> signInShared() async {
    final response = await harness.fallbackLogin(_sharedPassword);
    expect(response.statusCode, 200);
    return cookiesOf(response)[sessionCookieName] ?? '';
  }

  Future<int> archiveStatus(
    String session, {
    String method = 'GET',
    String path = racesPath,
  }) async => (await harness.send(
    method,
    path,
    cookies: {sessionCookieName: session},
    headers: webClient,
    handler: harness.archive,
  )).statusCode;

  Future<List<WebSession>> sessionsForOwner() async {
    final token = await harness.deviceToken(owner, enrollment.deviceId);
    return decodeOk(
      await harness.send(
        'GET',
        sessionsPath,
        headers: harness.withToken(token),
      ),
      decodeWebSessions,
    );
  }

  test('opens the archive read-only under a common name', () async {
    // ACT
    final response = await harness.fallbackLogin(_sharedPassword);

    // ASSERT
    final account = await decodeOk(response, decodeAccountInfo);
    expect(account.name, sharedAccountName);
    expect(account.role, UserRole.crew);
    final session = cookiesOf(response)[sessionCookieName] ?? '';
    expect(await archiveStatus(session), 200);
    expect(await archiveStatus(session, method: 'POST'), 403);
    expect(await archiveStatus(session, method: 'DELETE'), 403);
    expect(await archiveStatus(session, path: exportPath), 403);
  });

  test('shows the owner where each sign-in came from, quietly', () async {
    // ACT
    await signInShared();
    await harness.fallbackLogin(_sharedPassword, ip: _elsewhere);

    // ASSERT
    final sessions = await sessionsForOwner();
    expect(sessions.map((session) => session.userName).toSet(), {
      sharedAccountName,
    });
    expect(sessions.map((session) => session.ip).toSet(), {
      browserIp,
      _elsewhere,
    });
    final known = sessions.singleWhere((session) => session.ip == browserIp);
    expect(known.city, 'Budapest');
    expect(known.browser, isNotNull);
    expect(known.isSuspicious, isFalse);
    final token = await harness.deviceToken(owner, enrollment.deviceId);
    final banner = await decodeOk(
      await harness.send('GET', bannerPath, headers: harness.withToken(token)),
      decodeLoginBanner,
    );
    expect(banner.suspicious, isEmpty);
  });

  test('leaves the password of the owner and the codes working', () async {
    // ARRANGE
    await harness.setPassword(owner, enrollment.deviceId, _ownerPassword);

    // ACT
    final byPassword = await harness.fallbackLogin(_ownerPassword);
    final byCode = await harness.fallbackLogin(enrollment.recoveryCodes.first);

    // ASSERT
    expect(await decodeOk(byPassword, decodeAccountInfo), enrollment.account);
    expect(await decodeOk(byCode, decodeAccountInfo), enrollment.account);
  });

  test('a new password shuts out whoever holds the old one', () async {
    // ARRANGE
    final session = await signInShared();

    // ACT
    await harness.setSharedPassword('$_sharedPassword-uj');

    // ASSERT
    expect(await archiveStatus(session), 401);
    expect((await harness.fallbackLogin(_sharedPassword)).statusCode, 401);
    expect(
      (await harness.fallbackLogin('$_sharedPassword-uj')).statusCode,
      200,
    );
  });

  test('typos on one network do not lock out the others', () async {
    // ARRANGE
    for (var i = 0; i < 5; i++) {
      await harness.fallbackLogin('rossz-jelszo-$i');
    }

    // ACT
    final here = await harness.fallbackLogin(_sharedPassword);
    final there = await harness.fallbackLogin(_sharedPassword, ip: _elsewhere);

    // ASSERT
    expect(here.statusCode, 429);
    expect(there.statusCode, 200);
  });

  test('caps the attempts of all networks together', () async {
    // ARRANGE
    final capped = AuthHarness(totalFallbackLimit: 2);
    addTearDown(capped.close);
    await capped.enroll(owner);

    // ACT
    final statuses = [
      for (final ip in ['192.0.2.1', '192.0.2.2', '192.0.2.3'])
        (await capped.fallbackLogin('rossz-jelszo-1', ip: ip)).statusCode,
    ];

    // ASSERT
    expect(statuses, [401, 401, 429]);
  });

  test('no phone can join as the shared account', () async {
    // ARRANGE
    final shared = await _sharedMember(harness, owner, enrollment.deviceId);
    final (:qr, binding: _) = await harness.openLoginRequest();
    final ticket = await decodeOk(
      await harness.submitJoin(TestPhone.second(), qr),
      decodeJoinTicket,
      status: 201,
    );

    // ACT
    final response = await harness.approveJoin(
      owner,
      enrollment.deviceId,
      ticket.joinRequestId,
      memberId: shared.account.userId,
    );

    // ASSERT
    expect(await errorOf(response), const NotAllowed());
  });
}

/// A kozos fiok a tulajdonos taglistajabol.
Future<MemberInfo> _sharedMember(
  AuthHarness harness,
  TestPhone owner,
  String ownerDeviceId,
) async {
  final token = await harness.deviceToken(owner, ownerDeviceId);
  final members = await decodeOk(
    await harness.send('GET', membersPath, headers: harness.withToken(token)),
    decodeMembers,
  );
  return members.singleWhere(
    (member) => member.account.name == sharedAccountName,
  );
}
