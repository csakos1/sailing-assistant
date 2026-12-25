import 'package:web_server/src/auth/fallback_backoff.dart';
import 'package:web_server/src/auth/utc_now.dart';

// Ennyi hálózat fölött a várakozás nélküli számlálók kitakarítódnak, hogy
// a sok különböző cím ne növelje korlátlanul a memóriát.
const int _sweepThreshold = 4096;

/// A jelszavas belépés várakozása hálózatonként (ADR 0060 D4).
///
/// Egyetlen közös számláló mellett öt elgépelés az egész csapatot kizárná,
/// és egy idegen is le tudná tiltani a belépést. A sok hálózatról jövő
/// próbálkozást az `AuthRateLimits` összesített korlátja fogja meg.
final class FallbackBackoffs {
  /// Várakozások a [now] óra szerint.
  FallbackBackoffs({DateTime Function() now = utcNow}) : _now = now;

  final DateTime Function() _now;
  final Map<String, FallbackBackoff> _byNetwork = {};

  /// A [network] számlálója; az első kérésnél új.
  FallbackBackoff of(String network) {
    final known = _byNetwork[network];
    if (known != null) return known;
    if (_byNetwork.length >= _sweepThreshold) {
      _byNetwork.removeWhere((_, backoff) => backoff.isIdle);
    }
    return _byNetwork[network] = FallbackBackoff(now: _now);
  }
}
