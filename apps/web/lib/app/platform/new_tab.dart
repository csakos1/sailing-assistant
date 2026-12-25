// Egy oldal megnyitása új böngészőlapon (ADR 0059 D5). A böngészős
// változat csak a webes buildbe kerül; a VM-en futó tesztekben üres.
export 'new_tab_stub.dart' if (dart.library.js_interop) 'new_tab_browser.dart';
