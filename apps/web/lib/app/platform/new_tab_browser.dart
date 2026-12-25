import 'package:web/web.dart' as web;

/// A [href] megnyitása új lapon egy rejtett `<a target="_blank">`
/// kattintásával (ADR 0059 D5).
///
/// Azonos origónál a böngésző a `SameSite=Strict` munkamenet-cookie-t is
/// viszi. Kattintás kezelőjéből kell hívni, különben a böngésző felugró
/// ablakként tiltja. A `noopener` miatt az új lap nem éri el ezt az oldalt.
void openNewTab(String href) {
  final anchor = web.HTMLAnchorElement()
    ..href = href
    ..target = '_blank'
    ..rel = 'noopener'
    ..style.display = 'none';
  web.document.body?.appendChild(anchor);
  anchor
    ..click()
    ..remove();
}
