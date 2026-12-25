import 'package:drift/drift.dart';
import 'package:race_archive_api/race_archive_api.dart';
import 'package:web_server/src/auth_db/auth_database.dart';
import 'package:web_server/src/auth_db/auth_user.dart';
import 'package:web_server/src/auth_db/epoch_millis.dart';

/// A `users` tábla olvasó-írója (ADR 0051 D2, D10).
class UserRepository {
  /// Repository a [_database] fölött.
  UserRepository(this._database);

  final AuthDatabase _database;

  /// Az `owner`, vagy `null`, ha még nincs.
  Future<AuthUser?> owner() async {
    final query = _database.select(_database.users)
      ..where((row) => row.role.equals(UserRole.owner.name));
    final row = await query.getSingleOrNull();
    return row == null ? null : authUserFromRow(row);
  }

  /// A csapat közös fiókja, vagy `null`, ha nincs beállítva (ADR 0060 D1):
  /// az egyetlen `crew` fiók, amelynek jelszava van.
  Future<AuthUser?> sharedAccount() async {
    final query = _database.select(_database.users)
      ..where(
        (row) =>
            row.role.equals(UserRole.crew.name) & row.passwordHash.isNotNull(),
      )
      ..orderBy([(row) => OrderingTerm.asc(row.createdAtMs)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null ? null : authUserFromRow(row);
  }

  /// Az [id] fiók, vagy `null`, ha nincs ilyen.
  Future<AuthUser?> get(String id) async {
    final query = _database.select(_database.users)
      ..where((row) => row.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : authUserFromRow(row);
  }

  /// Minden fiók név (majd azonosító) szerint.
  Future<List<AuthUser>> listAll() async {
    final query = _database.select(_database.users)
      ..orderBy([
        (row) => OrderingTerm.asc(row.name),
        (row) => OrderingTerm.asc(row.id),
      ]);
    return [for (final row in await query.get()) authUserFromRow(row)];
  }

  /// Az [id] fiók új [name]-mel; `null`, ha nincs ilyen fiók.
  Future<AuthUser?> rename(String id, String name) async {
    final rows =
        await (_database.update(_database.users)
              ..where((row) => row.id.equals(id)))
            .writeReturning(UsersCompanion(name: Value(name)));
    return rows.isEmpty ? null : authUserFromRow(rows.single);
  }

  /// Az [id] fiók törlése; a külső kulcsok az eszközeit, tokenjeit és
  /// munkameneteit is viszik (ADR 0051 Addendum 5 M7). `true`, ha volt mit
  /// törölni.
  Future<bool> delete(String id) async {
    final deleted = await (_database.delete(
      _database.users,
    )..where((row) => row.id.equals(id))).go();
    return deleted == 1;
  }

  /// Az [id] fiók jelszavának PHC-hash-e, vagy `null`, ha nincs jelszó vagy
  /// fiók (csak a tartalék belépés olvassa, Addendum 6 N2).
  Future<String?> passwordHashOf(String id) async {
    final query = _database.select(_database.users)
      ..where((row) => row.id.equals(id));
    return (await query.getSingleOrNull())?.passwordHash;
  }

  /// Az [id] fiók új jelszó-hash-e [now] beállítási idővel; `true`, ha volt
  /// ilyen fiók.
  Future<bool> setPasswordHash(
    String id,
    String passwordHash, {
    required DateTime now,
  }) async {
    final updated =
        await (_database.update(
          _database.users,
        )..where((row) => row.id.equals(id))).write(
          UsersCompanion(
            passwordHash: Value(passwordHash),
            passwordSetAtMs: Value(toEpochMillis(now)),
          ),
        );
    return updated == 1;
  }

  /// Új fiók; a visszaolvasott rekord.
  ///
  /// Második `owner` beszúrásakor a DB egyedi indexe hibát dob: a hívó a
  /// tranzakcióban előbb az [owner]-t nézi.
  Future<AuthUser> insert({
    required String id,
    required String name,
    required UserRole role,
    required DateTime now,
  }) async {
    final row = await _database
        .into(_database.users)
        .insertReturning(
          UsersCompanion.insert(
            id: id,
            name: name,
            role: role.name,
            createdAtMs: toEpochMillis(now),
          ),
        );
    return authUserFromRow(row);
  }
}

/// Egy `users` sor mint [AuthUser]; a repository-k közös leképezése.
AuthUser authUserFromRow(UserRow row) => AuthUser(
  id: row.id,
  name: row.name,
  role: UserRole.values.byName(row.role),
  createdAt: fromEpochMillis(row.createdAtMs),
  passwordSetAt: fromOptionalEpochMillis(row.passwordSetAtMs),
);
