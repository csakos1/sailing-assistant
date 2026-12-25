import 'dart:typed_data';

import 'package:race_archive_api/race_archive_api.dart';
import 'package:shared/shared.dart';
import 'package:web_server/src/auth/account_info_of.dart';
import 'package:web_server/src/auth/client_network.dart';
import 'package:web_server/src/auth/enrollment_service.dart';
import 'package:web_server/src/auth/fallback_backoffs.dart';
import 'package:web_server/src/auth/password_hasher.dart';
import 'package:web_server/src/auth/recovery_codes.dart';
import 'package:web_server/src/auth/session_service.dart';
import 'package:web_server/src/auth/utc_now.dart';
import 'package:web_server/src/auth_db/auth_user.dart';
import 'package:web_server/src/auth_db/recovery_code_repository.dart';
import 'package:web_server/src/auth_db/session_repository.dart';
import 'package:web_server/src/auth_db/user_repository.dart';

/// Egy sikeres tartalék belépés: a fiók és a session tokenje.
typedef FallbackSignIn = ({AccountInfo account, String session});

/// A beírt szöveghez tartozó fiók és a belépés módja.
typedef _Match = ({AuthUser user, LoginMethod method});

// Egy olyan „kód-hash", amely egy valódi kódé sem lehet (a valódiak 32
// bájtos HMAC-ok): a nem kód alakú szövegre is fut egy keresés.
final Uint8List _absentCodeDigest = Uint8List(1);

/// Belépés a weben egy mezővel (ADR 0051 D6, Addendum 3 K10, Addendum 6
/// N2, N3; ADR 0060 D2): a csapat közös jelszavával, vagy az `owner`
/// jelszavával, illetve helyreállító kódjával.
///
/// Minden hiba ugyanaz a `NotAuthenticated`, és minden sikertelen
/// próbálkozás pontosan két argon2id-ellenőrzést és egy kód-keresést
/// futtat: sem a válasz, sem az idő nem árulja el, van-e jelszó vagy közös
/// fiók, kódot próbáltak-e, vagy létezik-e `owner`.
class FallbackLoginService {
  /// Szolgáltatás a fiókok, a kódok és a sessionök fölött.
  FallbackLoginService({
    required UserRepository users,
    required RecoveryCodeRepository recoveryCodes,
    required RecoveryCodeDigest digestRecoveryCode,
    required PasswordHasher hasher,
    required SessionService sessions,
    required FallbackBackoffs backoffs,
    DateTime Function() now = utcNow,
  }) : _users = users,
       _recoveryCodes = recoveryCodes,
       _digestRecoveryCode = digestRecoveryCode,
       _hasher = hasher,
       _sessions = sessions,
       _backoffs = backoffs,
       _now = now {
    // A rögzített hash már most készül: az első próbálkozás így sem fut
    // eggyel többet, az idő nem árulja el, hogy nincs jelszó (K10). Az
    // `ignore` csak a kezeletlen hibát nyeli el; a későbbi `await` látja.
    _placeholderHash.ignore();
  }

  final UserRepository _users;
  final RecoveryCodeRepository _recoveryCodes;
  final RecoveryCodeDigest _digestRecoveryCode;
  final PasswordHasher _hasher;
  final SessionService _sessions;
  final FallbackBackoffs _backoffs;
  final DateTime Function() _now;

  // Egy rögzített hash a jelszó nélküli esetre; egyszer készül, induláskor,
  // ugyanazzal a költséggel, mint a valódi hash-ek.
  late final Future<String> _placeholderHash = _hasher.hash(
    'foretack-placeholder-password',
  );

  /// Belépés a [secret]-tel a [browser] böngészőnek.
  ///
  /// A várakozás alatt (`TooManyAttempts`) nem fut ellenőrzés, így a helyes
  /// jelszó sem enged be.
  Future<Result<FallbackSignIn, ApiError>> signIn(
    String secret, {
    required SessionOrigin browser,
  }) async {
    final backoff = _backoffs.of(clientNetworkOf(browser.ip));
    final wait = backoff.tryBegin();
    if (wait != null) return Err(TooManyAttempts(_roundUpSeconds(wait)));
    _Match? match;
    try {
      match = await _matchOf(secret);
    } finally {
      // Egy váratlan hiba is próbálkozásnak számít: a foglalás nem
      // maradhat nyitva.
      backoff.end(isSuccess: match != null);
    }
    if (match == null) return const Err(NotAuthenticated());
    final (:user, :method) = match;
    final session = await _sessions.start(
      userId: user.id,
      method: method,
      origin: browser,
      isShared: user.isShared,
    );
    return Ok((account: accountInfoOf(user), session: session));
  }

  // A közös jelszó az első. Ha az `owner` ugyanazt a jelszót állítaná be,
  // így a kevesebb jogú fiók nyílik meg, nem a csapat kap szerkesztést.
  Future<_Match?> _matchOf(String secret) async {
    final shared = await _users.sharedAccount();
    final isSharedPassword = await _matchesPassword(secret, shared);
    if (shared != null && isSharedPassword) {
      return (user: shared, method: LoginMethod.password);
    }
    final owner = await _users.owner();
    final isPassword = await _matchesPassword(secret, owner);
    final isCode = await _consumesCode(secret, owner);
    if (owner == null || (!isPassword && !isCode)) return null;
    return (
      user: owner,
      method: isCode ? LoginMethod.recoveryCode : LoginMethod.password,
    );
  }

  // Mindig pontosan egy argon2id: a valódi hash ellen, ha van jelszó és a
  // szöveg elfogadható hosszú; különben a rögzített hash ellen.
  Future<bool> _matchesPassword(String secret, AuthUser? user) async {
    final stored = user == null ? null : await _users.passwordHashOf(user.id);
    final comparable = stored != null && isAcceptablePassword(secret)
        ? stored
        : null;
    final isMatch = await _hasher.verify(
      secret,
      comparable ?? await _placeholderHash,
    );
    return comparable != null && isMatch;
  }

  // Mindig pontosan egy kód-keresés; nem kód alakú szövegre egy biztosan
  // nem létező hash-sel.
  Future<bool> _consumesCode(String secret, AuthUser? owner) async {
    final normalized = normalizeRecoveryCode(secret);
    final digest = normalized == null
        ? _absentCodeDigest
        : _digestRecoveryCode(normalized);
    final isConsumed = await _recoveryCodes.consume(
      digest,
      userId: owner?.id ?? '',
      now: _now(),
    );
    return normalized != null && owner != null && isConsumed;
  }

  static int _roundUpSeconds(Duration wait) {
    final seconds = (wait.inMilliseconds + 999) ~/ 1000;
    return seconds < 1 ? 1 : seconds;
  }
}
