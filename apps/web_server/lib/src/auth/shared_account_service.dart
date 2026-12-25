import 'package:race_archive_api/race_archive_api.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';
import 'package:web_server/src/auth/password_hasher.dart';
import 'package:web_server/src/auth/session_closer.dart';
import 'package:web_server/src/auth/utc_now.dart';
import 'package:web_server/src/auth_db/auth_database.dart';
import 'package:web_server/src/auth_db/user_repository.dart';

/// A közös fiók neve, ahogy a web jobb felső sarkában és a telefon „Webes
/// belépések" listájában látszik (ADR 0060 D1).
const String sharedAccountName = 'Fiók';

/// A közös jelszó beállításának eredménye: új-e a fiók, és hány munkamenet
/// zárult le.
typedef SharedPasswordChange = ({bool isNewAccount, int closedSessions});

/// Miért nem állítható be egy közös jelszó.
enum SharedPasswordProblem {
  /// Túl rövid vagy túl hosszú (`isAcceptablePassword`).
  unacceptableLength,

  /// Ugyanaz, mint az `owner` jelszava.
  sameAsOwner,
}

/// A csapat közös fiókjának beállítása a VPS-ről, a `set_shared_password`
/// CLI-vel (ADR 0060 D3).
///
/// Az első hívás létrehozza a fiókot, a többi jelszót cserél. A csere
/// minden munkamenetet lezár, amely a közös jelszóval nyílt: aki az újat
/// nem kapja meg, kint marad.
class SharedAccountService {
  /// Szolgáltatás a [_database] fölött, a [hasher] költségével.
  SharedAccountService(
    this._database, {
    required PasswordHasher hasher,
    DateTime Function() now = utcNow,
    String Function() newId = _uuidV4,
  }) : _hasher = hasher,
       _now = now,
       _newId = newId;

  final AuthDatabase _database;
  final PasswordHasher _hasher;
  final DateTime Function() _now;
  final String Function() _newId;

  /// Az új közös jelszó: [password].
  Future<Result<SharedPasswordChange, SharedPasswordProblem>> setPassword(
    String password,
  ) async {
    if (!isAcceptablePassword(password)) {
      return const Err(SharedPasswordProblem.unacceptableLength);
    }
    if (await _isOwnerPassword(password)) {
      return const Err(SharedPasswordProblem.sameAsOwner);
    }
    final hash = await _hasher.hash(password);
    final (:userId, :isNew) = await _database.transaction(() async {
      final users = UserRepository(_database);
      final now = _now();
      final existing = await users.sharedAccount();
      final account =
          existing ??
          await users.insert(
            id: _newId(),
            name: sharedAccountName,
            role: UserRole.crew,
            now: now,
          );
      await users.setPasswordHash(account.id, hash, now: now);
      return (userId: account.id, isNew: existing == null);
    });
    // Csak az új jelszó után: egy közben a régivel nyíló munkamenet is
    // lezárul.
    final closed = await SessionCloser(
      _database,
      now: _now,
    ).closeUserSessions(userId);
    return Ok((isNewAccount: isNew, closedSessions: closed ?? 0));
  }

  Future<bool> _isOwnerPassword(String password) async {
    final users = UserRepository(_database);
    final owner = await users.owner();
    if (owner == null) return false;
    final hash = await users.passwordHashOf(owner.id);
    return hash != null && await _hasher.verify(password, hash);
  }
}

String _uuidV4() => const Uuid().v4();
