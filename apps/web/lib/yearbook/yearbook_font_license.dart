import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A Saira OFL-licencének regisztrálása (ADR 0041 D8, ADR 0059 D5).
///
/// A Sairát csak a web hozza magával, ezért nem a `foretack_ui`
/// `registerFontLicenses`-ében áll. A collector ugyanúgy lusta: a szöveget
/// csak a licenc-lap megnyitása olvassa be.
void registerYearbookFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL-Saira.txt');
    yield LicenseEntryWithLineBreaks(const ['Saira'], text);
  });
}
