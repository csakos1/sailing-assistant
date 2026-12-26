import 'package:flutter/material.dart';
import 'package:foretack_web/auth/sign_in/qr_sign_in_panel.dart';
import 'package:foretack_web/auth/sign_in/sign_in_link.dart';
import 'package:foretack_web/l10n/web_localizations.dart';
import 'package:race_archive_api/race_archive_api.dart';

/// A QR-belépés egy link mögött, telefonra (ADR 0061 D7): a telefon a
/// saját képernyőjét nem tudja beolvasni, ezért a QR itt csak kérésre
/// látszik.
///
/// Amíg zárva van, a [QrSignInPanel] nem épül fel, így a web belépési
/// kérést sem nyit a szerveren.
///
/// A `WebLocalizations.of(context)!` biztonságos: a `MaterialApp`
/// regisztrálja a delegátorokat.
class CollapsedQrSignIn extends StatefulWidget {
  /// Link; a kinyitott panel sikeres belépését az [onSignedIn] kapja.
  const CollapsedQrSignIn({required this.onSignedIn, super.key});

  /// A sikeres belépés a fiókkal.
  final void Function(AccountInfo account) onSignedIn;

  @override
  State<CollapsedQrSignIn> createState() => _CollapsedQrSignInState();
}

class _CollapsedQrSignInState extends State<CollapsedQrSignIn> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) => _isOpen
      ? QrSignInPanel(onSignedIn: widget.onSignedIn)
      : SignInLink(
          label: WebLocalizations.of(context)!.signInShowQr,
          onPressed: () => setState(() => _isOpen = true),
        );
}
