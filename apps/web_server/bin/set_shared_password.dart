import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:race_archive_api/race_archive_api.dart';
import 'package:shared/shared.dart';
import 'package:web_server/src/auth/password_hasher.dart';
import 'package:web_server/src/auth/random_bytes.dart';
import 'package:web_server/src/auth/shared_account_service.dart';
import 'package:web_server/src/auth_db/cli_auth_database.dart';
import 'package:web_server/src/cli/missing_files.dart';

// A csapat közös webes jelszavának beállítása vagy cseréje a VPS-en (ADR
// 0060 D3). Kétszer kéri, a képernyőn nem látszik; a jelszó sem
// kapcsolóként, sem fájlként nem adható meg, hogy ne kerüljön a
// parancstörténetbe. A csere a közös jelszóval nyílt munkameneteket
// lezárja; a szerver futhat közben.
//
//   dart run web_server:set_shared_password \
//     --auth-db /var/lib/foretack/auth.sqlite
Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('auth-db', help: 'A hitelesítés SQLite-fájlja (kötelező).');

  final String authDbPath;
  try {
    final options = parser.parse(arguments);
    authDbPath =
        options.option('auth-db') ??
        (throw const FormatException('--auth-db: kötelező kapcsoló'));
  } on FormatException catch (error) {
    stderr
      ..writeln(error.message)
      ..writeln(parser.usage);
    exitCode = 64;
    return;
  }

  final missing = missingFileLines({'auth-db': authDbPath});
  if (missing.isNotEmpty) {
    missing.forEach(stderr.writeln);
    exitCode = 66;
    return;
  }

  final password = _readHidden('Új közös jelszó: ');
  if (password != _readHidden('Még egyszer: ')) {
    stderr.writeln('A két jelszó nem egyezik; nem változott semmi.');
    exitCode = 65;
    return;
  }

  final database = openAuthDatabaseForCli(authDbPath);
  try {
    final service = SharedAccountService(
      database,
      hasher: const PasswordHasher(randomBytes: secureRandomBytes),
    );
    switch (await service.setPassword(password)) {
      case Ok(value: (:final isNewAccount, :final closedSessions)):
        stdout.writeln(
          isNewAccount
              ? 'A közös fiók létrejött, a jelszava beállítva.'
              : 'A közös jelszó cserélve; lezárt munkamenet: $closedSessions.',
        );
      case Err(:final error):
        stderr.writeln(_describe(error));
        exitCode = 65;
    }
  } finally {
    await database.close();
  }
}

String _describe(SharedPasswordProblem problem) => switch (problem) {
  SharedPasswordProblem.unacceptableLength =>
    'A jelszó $minimumPasswordLength–$maximumPasswordLength karakter legyen; '
        'nem változott semmi.',
  SharedPasswordProblem.sameAsOwner =>
    'Ez a tulajdonos saját jelszava; adj meg másikat. Nem változott semmi.',
};

String _readHidden(String prompt) {
  stderr.write(prompt);
  // Terminál nélkül (pl. egy csőből) nincs mit elrejteni.
  if (!stdin.hasTerminal) return stdin.readLineSync(encoding: utf8) ?? '';
  stdin.echoMode = false;
  try {
    return stdin.readLineSync(encoding: utf8) ?? '';
  } finally {
    stdin.echoMode = true;
    stderr.writeln();
  }
}
