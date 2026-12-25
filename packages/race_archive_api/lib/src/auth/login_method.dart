/// Hogyan lépett be egy webes munkamenet (ADR 0051 D7).
///
/// A `name` a dróton és az `auth.sqlite`-ban is ugyanez a szöveg; az app a
/// munkamenet-sorban `QR`, `JELSZÓ`, `KÓD` címkét mutat (Addendum 1 H9).
enum LoginMethod {
  /// QR-kód és ujjlenyomat a telefonon.
  qr,

  /// Jelszó: az `owner` sajátja, vagy a csapat közös jelszava (ADR 0060).
  password,

  /// Helyreállító kód (csak az `owner`).
  recoveryCode,
}
