import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:race_archive_api/race_archive_api.dart';
import 'package:shared/shared.dart';
import 'package:test/test.dart';
import 'package:web_server/src/auth/password_hasher.dart';
import 'package:web_server/src/auth/random_bytes.dart';
import 'package:web_server/src/auth/shared_account_service.dart';
import 'package:web_server/src/auth_db/auth_database.dart';
import 'package:web_server/src/auth_db/session_repository.dart';
import 'package:web_server/src/auth_db/user_repository.dart';

// A kozos fiok beallitasa a VPS-rol (ADR 0060 D1, D3) egy memoriabeli
// auth.sqlite-on: Akos a tulajdonos, Bence telefonos tag.

const String _password = 'proba-kozos-jelszo';
const String _ownerPassword = 'proba-sajat-jelszo';
final DateTime _now = DateTime.utc(2026, 12, 25, 21);

const PasswordHasher _hasher = PasswordHasher(
  randomBytes: secureRandomBytes,
  parameters: PasswordHashParameters(
    memoryKiB: 8,
    iterations: 1,
    parallelism: 1,
  ),
);

void main() {
  late AuthDatabase database;
  late UserRepository users;
  late SessionRepository sessions;
  late SharedAccountService service;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    database = AuthDatabase(NativeDatabase.memory());
    users = UserRepository(database);
    sessions = SessionRepository(database);
    service = SharedAccountService(
      database,
      hasher: _hasher,
      now: () => _now,
      newId: () => 'u-kozos',
    );
    await users.insert(
      id: 'u-akos',
      name: 'Ákos',
      role: UserRole.owner,
      now: _now,
    );
    await users.setPasswordHash(
      'u-akos',
      await _hasher.hash(_ownerPassword),
      now: _now,
    );
    await users.insert(
      id: 'u-bence',
      name: 'Bence',
      role: UserRole.crew,
      now: _now,
    );
  });

  tearDown(() => database.close());

  Future<void> addSession(String id, String userId, int digest) =>
      sessions.insert(
        id: id,
        tokenDigest: Uint8List.fromList(List.filled(32, digest)),
        userId: userId,
        method: LoginMethod.password,
        origin: (ip: '198.51.100.20', browser: null, os: null),
        now: _now,
      );

  test('creates a read-only account the first time', () async {
    // ACT
    final result = await service.setPassword(_password);

    // ASSERT
    expect(
      result,
      const Ok<SharedPasswordChange, SharedPasswordProblem>((
        isNewAccount: true,
        closedSessions: 0,
      )),
    );
    final account = await users.sharedAccount();
    expect(account?.id, 'u-kozos');
    expect(account?.name, sharedAccountName);
    expect(account?.role, UserRole.crew);
    expect(account?.isShared, isTrue);
  });

  test('changes the password and closes only the shared sessions', () async {
    // ARRANGE
    await service.setPassword(_password);
    await addSession('s-1', 'u-kozos', 1);
    await addSession('s-2', 'u-kozos', 2);
    await addSession('s-3', 'u-bence', 3);

    // ACT
    final result = await service.setPassword('$_password-uj');

    // ASSERT
    expect(
      result,
      const Ok<SharedPasswordChange, SharedPasswordProblem>((
        isNewAccount: false,
        closedSessions: 2,
      )),
    );
    expect(await sessions.idsOfUser('u-kozos'), isEmpty);
    expect(await sessions.idsOfUser('u-bence'), ['s-3']);
    expect(await users.listAll(), hasLength(3));
    final hash = await users.passwordHashOf('u-kozos') ?? '';
    expect(await _hasher.verify('$_password-uj', hash), isTrue);
    expect(await _hasher.verify(_password, hash), isFalse);
  });

  test('refuses a short password and changes nothing', () async {
    final result = await service.setPassword('rovid');

    expect(
      result,
      const Err<SharedPasswordChange, SharedPasswordProblem>(
        SharedPasswordProblem.unacceptableLength,
      ),
    );
    expect(await users.sharedAccount(), isNull);
  });

  test('refuses the password of the owner', () async {
    final result = await service.setPassword(_ownerPassword);

    expect(
      result,
      const Err<SharedPasswordChange, SharedPasswordProblem>(
        SharedPasswordProblem.sameAsOwner,
      ),
    );
    expect(await users.sharedAccount(), isNull);
  });

  test('neither the owner nor a phone member is the shared account', () async {
    final owner = await users.owner();
    final member = await users.get('u-bence');

    expect(owner?.isShared, isFalse);
    expect(member?.isShared, isFalse);
    expect(await users.sharedAccount(), isNull);
  });
}
