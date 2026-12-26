# Deferred items

Strukturált lista a **tudatosan halasztott** munkáról. Egyetlen forrás
arra, hogy mi nem felejtődik el, csak nem a most aktív commit témája.

Új deferred item ide kerül; ahogy egy item bekerül egy commitba, a fenti
listáról a `Done` szakaszba mozgatjuk a kapcsolódó commit hash-csel.
A `Done` szakasz egy idő után törölhető, mert git history-ban
visszakereshető.

Minden bejegyzés:
- **Mi** — a feladat tömör leírása
- **Mikor** — célzott pont, ahol be kell érkeznie
- **Miért halasztva** — 1–2 mondat indok
- **Hivatkozás** — kód vagy `ARCHITECTURE.md` szakasz, ahol említve van

---

## Domain / kód

### `Bearing - Angle = Bearing` operátor
- **Mi**: `operator -(Angle)` overload a `Bearing`-en. Szemantikailag
  `bearing - angle == bearing + (-angle)`, ugyanazon referencia-rendszer
  megőrzése és `[0, 360)` modulo wrap mellett.
- **Mikor**: ha egy use case első natural call-site-ja felmerül; akkor
  egy ~5 soros operator + 2-3 teszt egy önálló commitban
  (`feat(domain): add Bearing - Angle subtraction operator`).
- **Miért halasztva**: YAGNI. A 7.x use case-ekben jelenleg nincs
  natural call-site, és a `Bearing + (-angle)` redundánsan lefedi az
  esetet. A külön operator növelné a felületet (doc, teszt) anélkül,
  hogy értéket adna; ha mégis igazoltan kéri valamelyik downstream
  számítás (pl. wind-shift trend visszafelé extrapolációja vagy
  predicted TWD retrograde), önálló commit kerül rá.
- **Hivatkozás**: `packages/domain/lib/src/value_objects/bearing.dart`;
  `ARCHITECTURE.md` 7.5.

### `WindObservation.fromWindData(data, boatState)` named factory
- **Mi**: WindData + BoatState → WindObservation konverziós factory.
  Logika: ha `wind.trueDirectionGround != null` direkt; különben ha
  `wind.trueAngleWater != null && boatState.headingTrue != null`,
  akkor TWD = headingTrue + trueAngleWater; egyébként nem építhető.
- **Mikor**: Phase 4, a `windHistoryProvider` (`ARCHITECTURE.md` 8.3)
  implementációjakor.
- **Miért halasztva**: a Phase 1 entitás-szakasz célja csak az
  adatstruktúra; a konverzió use case-jellegű logika, és a "nullable
  vs Result" return-döntés akkor születik, amikor a teljes konverziós
  kontextus (provider + stream) rendelkezésre áll. A `WindObservation`
  class-doc `// TODO(Phase 4):` jelöléssel utal rá.
- **Hivatkozás**: `ARCHITECTURE.md` 8.3;
  `packages/domain/lib/src/entities/wind_observation.dart`.

### BoatState class-doc kiegészítés a "miért nem const" magyarázattal
- **Mi**: 2–3 soros bekezdés a `BoatState` class-doc-jában arról, hogy
  a property-access assert kizárja a const ctor-t.
- **Mikor**: opcionális, az `ARCHITECTURE.md` 5.x sync batch-csel
  együtt.
- **Miért halasztva**: a BoatState commit-body már rögzíti a
  trade-off-ot, alacsony prioritású.
- **Hivatkozás**: `packages/domain/lib/src/entities/boat_state.dart`.

---

## Tooling

### `tools/check.sh` workspace pre-flight szkript
- **Mi**: shell szkript ami `melos run analyze` + `melos run
  format-check` + releváns dart teszteket fut egyben, `tee
  /tmp/preflight.log`-gal, hogy a VSCodium terminál ne zárjon be hiba
  esetén.
- **Mikor**: Phase 1 közepén/végén egy `chore(tools)` commit.
- **Miért halasztva**: jelenleg manuálisan összerakott inline
  diagnosztikai blokkok működnek, de ismétlődő copy-paste.

### Melos IntelliJ-IDE konfig generálás kikapcsolása
- **Mi**: a `pubspec.yaml` `melos:` szekciójában kikapcsolni az
  IntelliJ `.iml` generálást.
- **Mikor**: amikor időnk van rá, vagy az `.iml` zaj kifejezetten zavar.
- **Miért halasztva**: jelenleg a `.gitignore` `*.iml`-mintával véd, a
  zaj nem éles probléma.
- **Hivatkozás**: `pubspec.yaml` `melos:` szekció.

---

## Dokumentáció

### ARCHITECTURE.md sync az implementációhoz
- **Mi**: az alábbi szakaszok sync-elése a tényleges kóddal:
  - **5.1 Coordinate sample** — jelenleg csak default + throwing
    `checked` szerepel, a valódi API három entry-pointot ad
    (default + `checked` + `tryFromDegrees`).
  - **5.1 Bearing/Angle sample** — a doksi még nem mutatja a jelenlegi
    formát (három-konstruktor minta, reference enum a Bearing-en,
    `[-180, +180)` signed normalize az Angle-nél).
  - **15.5 pre-commit hook** — `melos run test:unit`-ot említ; a
    tényleges hook `analyze` + `format-check` (teszt nélkül, sebességért
    — a CI futtatja).
  - **17.1 `analysis_options.yaml` sample** — a 100-char konzisztens
    állapotot (`lines_longer_than_80_chars: false`) még nem tükrözi.
  - **5.2 Entitások — Equatable-alapú stílus** — a kódban Equatable
    package alapú `==`/`hashCode`/`toString` mind az entitásokon; a
    doksi még klasszikus mezőfelsorolást mutat copyWith-bekezdéssel.
  - **5.2 Mark, Race, RaceStatus** — a state-trojka invariáns
    (status × activeMarkIndex × timestamps), state-transition factory-k
    (`Race.create`, `start`, `roundCurrentMark`, `finish`), és a Mark
    `markedAsRounded` mintája rögzítendő.
  - **5.2 WindData partial-data tolerance** — a részleges adat tudatos
    design, `hasTrueWind` getter mint Warning-system hook.
  - **5.2 BoatState `effectiveDirection`** — 1.5 kt küszöb, trueNorth-
    only contract (nem fall-backel a magneticNorth-ra), Bearing-
    reference field-szintű invariánsok.
  - **5.2 MarkPrediction nullable courseCorrection** — `Angle?
    courseCorrection` szemantika ("on course" 0° vs "heading unknown"
    null) az `Angle.zero()` fallback helyett; az ETA invariáns
    (`eta == null ↔ etaSource == unknown`) is rögzítendő.
  - **5.2 WindObservation entitás explicit listázása** — a 7.4
    `CalculateWindShiftTrend` használja, a doksi 5.2-je nem említi.
  - **7.8 ComputeMarkPrediction courseCorrection pass-through** —
    `correction ?? Angle.zero()` cserélendő közvetlen `correction`-re a
    MarkPrediction nullable szemantikával konzisztensen.
- **Mikor**: önálló `docs(architecture): sync 5.1/15.5/17.1 with
  implementation` commit, ideálisan a Phase 1 hátralévő value
  objektumai (Distance, Speed) után, egyetlen rányárás-batch-ben.
- **Miért halasztva**: nem blokkoló — a kód a north star, a doksi
  utánamegy.

### `docs/deferred.md` említése az ARCHITECTURE.md-ben
- **Mi**: rövid utalás az ARCHITECTURE.md-ben (a 14. szakasz zárójában
  vagy az új 19.-ben) hogy az aktív halasztott elemek itt vannak.
- **Mikor**: a fenti doksi sync batch-csel együtt.
- **Miért halasztva**: önálló commitot nem érdemel; a sync batch
  természetes helye.

---

## Phase 2 (NMEA parsing) előkészületek

### YDVR-modell tisztázása
- **Mi**: `ARCHITECTURE.md` 18.1 szakasz pontosítása — melyik Yacht
  Devices eszközről van pontosan szó (YDWG-02 / YDVR-04 / egyéb), és
  milyen RAW formátumokat támogatunk.
- **Mikor**: Phase 2 kezdete előtt.
- **Miért halasztva**: Phase 1 a tiszta domain modell, ott nem releváns.

### Yacht Devices Voyage Data Reader + .DAT → YD RAW konverzió
- **Mi**: a YD szoftver telepítése (Wine vagy natív Windows VM?), és
  egy próba konverzió a meglévő hajós .DAT logokon YD RAW formátumba a
  replay teszthez.
- **Mikor**: Phase 2 előtt, közvetlenül a YDVR-modell pontosítás után.
- **Hivatkozás**: `ARCHITECTURE.md` 18.2.

---

## Phase 4 (Race management) előkészületek

### Bóya koordináták CSV
- **Mi**: a balatoni állandó bóják GPS koordinátáinak összegyűjtése és
  CSV formátumba öntése a race setup feature-höz.
- **Mikor**: Phase 4 előtt.
- **Hivatkozás**: `ARCHITECTURE.md` 18.3–18.4.

### YDWG-02 Wi-Fi gateway megrendelése
- **Mi**: a Yacht Devices YDWG-02 NMEA 2000 → WiFi gateway megrendelése
  a hajóra.
- **Mikor**: Phase 4–5 felé tartva, 2–3 hetes lead time-mal a balatoni
  szezonkezdés előtt.
- **Miért halasztva**: Phase 1–3 hardver-mentesen folytatható
  synthetikus YD RAW frame-ekkel és canboat sample-okkal. A hardver
  csak az élő stream integráció verifikálásához kell.
- **Hivatkozás**: handover; `ARCHITECTURE.md` 3.3.

---

## Phase 5+ (release engineering)

### Codecov upload a CI-ben
- **Mi**: GitHub Actions step ami `melos run test --coverage` outputot
  Codecov-ra tölt, PR-eken coverage delta visszajelzéssel.
- **Mikor**: amikor mindhárom rétegen (domain, data, application/
  presentation) érdemi teszt fut.
- **Hivatkozás**: `ARCHITECTURE.md` 16.1 (a doksi már említi
  halasztottként).

### `.github/workflows/build.yml` APK build pipeline
- **Mi**: main push-on automatikus phone + watch APK release build,
  artifact upload.
- **Mikor**: amikor van mit build-elni release-ként (Phase 5+).
- **Hivatkozás**: `ARCHITECTURE.md` 16.2 (a doksi tartalmazza a
  tervezett yaml-t).

---

---

## Phase 6 (Warning rendszer) — halasztott warningok

Az ADR 0014 D4 a §11 katalógusból a v1-be a `GatewayDisconnected`,
`GpsSignalLost`, `GpsTimeUnsynced` és `WindShiftTrendInsufficient`
warningokat kötötte be. Az alábbiak adat / seam / szabály hiányában
halasztva.

### `StaleData` warning
- **Mi**: per-adattípus (`wind` / `position` / `heading`) staleness
  warning a `staleness` Duration-nel.
- **Mikor**: amikor a state-providerek per-stream timestamp-et tartanak
  (a `BoatState` ma egyetlen `lastUpdate`-et hordoz).
- **Miért halasztva**: a jelenlegi egyetlen `lastUpdate`-bol nem bontható
  szét adattípusonként; per-stream idobélyeg nélkül a warning nem ad
  többletet a meglévo „elavult" chiphez.
- **Hivatkozás**: `ARCHITECTURE.md` §11.2;
  `apps/phone/lib/providers/boat_state_provider.dart`.

### `GpsImprecise` warning
- **Mi**: pontatlan fix warning a `hdop` értékkel.
- **Mikor**: amikor a GSA/GGA HDOP dekódolt domain-mezore kerül.
- **Miért halasztva**: a pipeline jelenleg nem dekódol HDOP-ot, a
  `BoatState` nem hordozza.
- **Hivatkozás**: `ARCHITECTURE.md` §11.2.

### `BatteryLow` warning
- **Mi**: alacsony telefon-akku warning (warning <20%, critical <10%).
- **Mikor**: amikor egy `battery_plus`-szeru platform-seam + provider
  bekerül (a `wakelock_plus` / `geolocator` mintájára).
- **Miért halasztva**: új platform-függoség és seam, külön koncern; a
  Fázis 6 fókuszának megorzéséért kihagyva (ADR 0014 D4).
- **Hivatkozás**: `ARCHITECTURE.md` §11.2.

### `WindSensorAnomaly` és `HeadingDrift` warning
- **Mi**: szél-szenzor anomália, illetve heading-drift (warning/info)
  warningok.
- **Mikor**: amikor a detektálási küszöb/szabály definiált (mi számít
  anomáliának; mekkora drift mennyi ido alatt).
- **Miért halasztva**: nincs definiált szabály; szabály nélkül a warning
  vagy zajt, vagy hamis biztonságot adna.
- **Hivatkozás**: `ARCHITECTURE.md` §11.2.

---

## Post-race megosztás (ADR 0036)

Az ADR 0036 „Halasztva” szakaszából emelve, a fullscreen track-nézet és a
PNG-export lezárásakor.

### Track-pont koppintás a fullscreen nézeten
- **Mi**: egy track-pontra bökve az adott pillanat ideje / sebessége /
  TWA-ja.
- **Miért nem most**: a v1 a nézet és az export köré épült; a pont-találat
  és a buborék önálló interakció-tervezést kíván.
- **Megjegyzés**: a felhasználó kifejezetten kérte a feljegyzését.

### Időtartam (versenyidő) a statisztikában
- **Mi**: `finishedAt.difference(startedAt)` a kép fejlécében és a detail
  statisztika-sorában.
- **Miért nem most**: technikailag egy sor, de előbb el kell dönteni, mit
  jelent a kézi start/finish gombnyomás versenyidőként. Külön döntés.

### PDF-kimenet a PNG mellé
- **Mi**: ugyanaz a kompozíció PDF-ben.
- **Miért nem most**: a megosztás célpontjai (üzenetküldők) képet várnak; a
  PDF-et az ADR 0036 „Elvetett alternatívák” szakasza tárgyalja.

### Offline tile-cache
- **Mi**: a térkép-csempék helyi gyorsítótára.
- **Miért nem most**: az ADR 0035 „Halasztva” szakasza már rögzíti. Az
  export offline használhatósága ettől függ: hálózat nélkül a kép ma szürke
  foltokkal készül, amiről a felhasználó figyelmeztetést kap (F2-D13).

### Az export felbontásának emelése
- **Mi**: 3× fölötti `pixelRatio` vagy nagyobb kivágás.
- **Miért nem most**: a raszter tile-ok a natív csempe-élességnél nem
  lesznek jobbak; érdemi nyereséghez vektoros tile-forrás kellene.

## Élő biztonsági térkép (ADR 0037)

Az ADR 0037 „Halasztva” szakaszából emelve, plusz amit az implementáció
közben tett hozzá. A csempe-csomag NEM stílus-kérdés: nélküle a képernyő
a vízen szürke háttérrel megy.

### Offline csempe-csomag
- **Mi**: a teljes tavat lefedő, a binárisba csomagolt raszter
  csempe-csomag, és a hozzá tartozó helyi tile-provider.
- **Mikor**: közvetlenül ezután, **saját ADR-rel (0038)**.
- **Miért nem most**: az ADR 0037 a képernyőt és a rétegeket zárta le; a
  csomag külön adat-pipeline-t, licenc-döntést és méret-tervet igényel.
- **Megjegyzés**: a Vulcan hotspotján a telefonnak NINCS internete
  (kipróbálva), tehát online fallback nem létezik — a mai `TileLayer` a
  vízen soha nem tölt. A csomagnak Keszthelytől Siófokig kell fednie,
  mert a jelölők több mint 60 km-en szórva vannak. Az OSM csempe-szervere
  a tömeges letöltést tiltja, tehát a csempéket elő kell állítani.
- **Hivatkozás**: ADR 0035 és 0037 „Halasztva”; a fenti post-race
  szakasz „Offline tile-cache” tétele ugyanezt a hiányt írja le a másik
  oldalról.

### Korridor / XTE és riasztási réteg (S3)
- **Mi**: a csatorna-korridor kirajzolása, kereszt-irányú eltérés, és
  riasztás, ha a hajó kilép belőle.
- **Miért nem most**: a v1 megmutat, nem ítél. A szektor-geometria és a
  riasztási szabály önálló tervezést kíván.
- **Megjegyzés**: ez lesz a `RestrictedArea` sarok-geometriájának második
  fogyasztója, lásd lentebb.

### A hiányzó nyolcadik északi kardinális
- **Mi**: a katalógus ma hét kardinálist ismer; a nyolcadik pozíciója
  nincs megmérve.
- **Miért nem most**: becsült pozíció nem kerül be (D17) — egy kitalált
  bója egy biztonsági képernyőn rosszabb, mint egy hiányzó, mert
  ugyanolyan magabiztosan néz ki.

### A képernyő ébrentartása a biztonsági térképen
- **Mi**: `screenWakeLockProvider`-varrat a `SafetyMapScreen`-re.
- **Miért nem most**: nem volt az ADR 0037 szeleteiben. A
  `LiveRaceScreen` már ébren tartja a kijelzőt, a térkép nem.
- **Megjegyzés**: a csőben épp ez a képernyő az, aminek ébren kellene
  maradnia. Kis munka, valós hiány.

### A siófoki platform és a `VK` bója egymásra csúszása
- **Mi**: a két jel kb. 23 méterre van egymástól, aktív versenyen
  egymásra ér a térképen.
- **Miért nem most**: az ADR elfogadta (két rekord, két különböző dolog);
  hogy zavaró-e, az on-device fog kiderülni.

### Zoom-küszöbös feliratozás (D15)
- **Mi**: a jelölő-feliratok csak egy zoom-szint fölött látszanának.
- **Miért nem most**: az N3b tudatosan küszöb nélkül ment — a küszöb
  állapotot és `setState`-et hozna egy ma állapotmentes rétegbe,
  tizennégy elemért. Kizoomolva a feliratok összeérhetnek.
- **Megjegyzés**: tudatos eltérés az ADR-től, nem kifelejtés.

### A fling újra elengedi a követést
- **Mi**: ha a térkép el van pöckölve és a fling még fut a
  középre-igazító gomb megnyomásakor, a fling gesztusként azonnal újra
  elengedi a követést.
- **Miért nem most**: a `flutter_map` 7.0.2-ben nincs publikus API a futó
  animáció megállítására. A hatás kicsi és önjavító: még egy koppintás.

### A `RestrictedArea` sarok-geometriája a presentationben él
- **Mi**: a négyzet négy sarkát a `restricted_area_outline.dart` vezeti
  le a `ProjectPositionAlongBearing`-gel.
- **Mikor**: amikor az S3 korridor-réteg is kérdezni fogja, hogy a hajó a
  területen belül van-e — akkor a geometria a domainbe kerül.
- **Miért nem most**: egy fogyasztó, négy hívás fix irányszögekkel; a
  domainben ma fogyasztó nélküli, drift-veszélyes kód lenne.

### A `Coordinate` → `LatLng` átváltás hat helyen él
- **Mi**: az egysoros `_toLatLng` a `TrackMap`, a `SafetyMapScreen`, a
  `safety_mark_layers`, a `boat_vector_layer`, a `boat_symbol_layer` és a
  `race_mark_layer` fájlokban ismétlődik.
- **Mikor**: a következő előfordulásnál, egyetlen megosztott helyre.
- **Miért nem most**: viselkedés-változás nélküli refaktor, ami a zöld,
  post-race `TrackMap`-et is megérintené; az offline csomag előbbre való.

## Automatikus éjszakai mód az órán (ADR 0039)

### Éjszakai mód a telefonon
- **Mi**: az `apps/phone` UI is napszakhoz igazodna, az órán bevált
  vörös-narancs rámpával.
- **Mikor**: ha a telefon a versenyen kézben lesz, nem zsebben.
- **Miért nem most**: a telefonon a drága rész nem a téma, hanem a
  biztonsági térkép raszter csempéje: azt csak `ColorFilter`-rel lehetne
  tintázni, az viszont a partvonalat is átfestené. Önálló probléma,
  önálló ADR-t érdemel.
- **Hivatkozás**: ADR 0039 D1.

### Napfény-téma (erős fényben)
- **Mi**: harmadik témaként világos hátterű, maximális kontrasztú
  színkészlet a déli napra.
- **Mikor**: ha egy on-device kör azt találja, hogy a mai sötét téma
  tűző napon nem olvasható.
- **Miért nem most**: nincs mért panasz; a téma-választó szerkezet
  (`nightModeProvider`) viszont már készen áll rá.

### Kézi felülbírálás és hangolható offset
- **Mi**: kapcsoló az órán, illetve a `nightModeOffset` felhasználói
  hangolása.
- **Mikor**: ha a számított küszöb a vízen zavarónak bizonyul.
- **Miért nem most**: a mód szándékosan automatikus, és az órán nincs
  beállítás-felület; a konstans egyetlen sor, a UI viszont teljes
  szelet lenne.
- **Hivatkozás**: ADR 0039 D7, D10.

### További tokenizálás fehér szivárgás esetén
- **Mi**: minden maradék, explicit szín nélküli `Text` tokenre állítása.
- **Mikor**: ha egy on-device kör mégis talál át nem váltó fehéret.
- **Miért nem most**: a két on-device kör egyetlen szivárgást sem talált
  — a D5 `ColorScheme`-rögzítése elégnek bizonyult.

## Foretack design-rendszer és az 1c élő képernyő (ADR 0041 + 0042)

Az ADR 0041 és az ADR 0042 „Halasztva" szakaszaiból emelve, plusz amit az
implementáció és az első on-device kör tett hozzá.

### Font-subsetelés
- **Mi**: a bundle-ölt TTF-ek latin-only vágása.
- **Mikor**: ha az APK-méret szemponttá válik.
- **Miért nem most**: a vágás a tömörítetlen ~978 KB-ot ~260-ra vinné (a
  valós APK-növekmény ma ~450 KB), de az IBM Plex OFL-je Reserved Font
  Name-es, tehát a subsetelt család átnevezést igényelne.
- **Hivatkozás**: ADR 0041 D9.

### A többi képernyő migrációja az 1c token-rétegre
- **Mi**: a verseny-lista, a detail, a biztonsági térkép és a fullscreen
  track-nézet elrendezésének átvitele (a design-dokumentum 1g, 1i, 1j
  és 1k lapjai). A setup/edit űrlapot az ADR 0044 1h szakasza elvitte.
- **Mikor**: képernyőnként, egyenként.
- **Miért nem most**: a paletta és a tipográfia app-szintű, tehát minden
  képernyő megkapta a tokeneket — az elrendezésük viszont még a régi. Ez a
  vegyes állapot tudatos.
- **Hivatkozás**: ADR 0041 (hatókör); ADR 0042 „Halasztva"; ADR 0044.

### A tizedesvessző kiterjesztése a többi képernyőre
- **Mi**: a phone-lokális vesszős formázás ma csak az élő képernyőn hat; a
  többi felület a `shared` pontos alakját mutatja (`1.85 km`).
- **Mikor**: az érintett képernyő migrációjával együtt.
- **Miért nem most**: a `shared` az óra igazságforrása is, és az óra
  kijelzése szándékosan nem változik.
- **Hivatkozás**: ADR 0042 D5.

### Az 1c geometria és a Martian Mono átvitele az órára
- **Mi**: a műszer-oszlop elrendezés és a szám-font órás megfelelője.
- **Miért nem most**: az óra saját design-rendszerrel megy (Saira /
  JetBrains Mono), és a v1-ben on-device igazolt. Külön döntés.
- **Hivatkozás**: ADR 0041 „Halasztva".

### Landscape / tablet elrendezés
- **Mi**: a műszer-oszlop és a sín fekvő elrendezése.
- **Miért nem most**: a képernyő verseny közben portrait-lockolt, fekvő
  nézetre nincs használati eset.
- **Hivatkozás**: ADR 0042 „Halasztva".

### A `formatVmgKnots` takarítása
- **Mi**: a `live_formatters.dart` `formatVmgKnots` függvényének nincs
  hívója.
- **Mikor**: önálló `refactor(phone)` commit.
- **Miért nem most**: nem az 1c átépítés hagyta árván (a
  `formatVmgWithTarget`-et igen, azt el is vitte), tehát nem annak a
  commitnak a témája.
- **Hivatkozás**: ADR 0042 „Halasztva".

### Az `ARCHITECTURE.md` §4.1 fájl-fája
- **Mi**: a fa több levélen elmarad — az ADR 0041 három `app/` fájlja, az
  ADR 0042 öt új `live_race/widgets/` fájlja és az ADR 0044 öt új
  widgetje (`section_label.dart`, `mark_row_card.dart`,
  `form_action_bar.dart`, `race_list_row.dart`, `list_action_bar.dart`)
  sem szerepel benne.
- **Mikor**: a doksi-sync batch-csel.
- **Miért nem most**: tudatosan halasztott, nem blokkol.

### A sáv-váz kiemelése közös widgetbe
- **Mi**: a `ListActionBar` (lajstrom) és a `LiveRaceScreen`
  `_roundMarkButton`-je ugyanazt a keretet rajzolja: felső 1 dp hairline,
  `SafeArea(top: false)`, fix 60 dp magasság, radius és padding nélkül.
- **Mikor**: az első olyan fogyasztóra, amelyik a **tartalmat** is osztja,
  vagy ha a sáv geometriája változik és két helyen kellene követni.
- **Miért nem most**: csak a keret közös, a tartalom nem — a lajstromon két
  fél, elválasztó vonallal és 14-es feliratokkal, az élő képernyőn egyetlen
  teljes szélességű gomb 18-cal. A kiemelés ma egy néhány soros vázért
  nyúlna bele egy frissen on-device igazolt képernyőbe.
- **Hivatkozás**: ADR 0042 Addendum 2; ADR 0044 D14, D17.

---

## CRUD-képernyők: a design-rendszer alkalmazása (ADR 0044)

Az ADR 0044 képernyő-szakaszaiból eredő halasztott tételek: 1h
(`RaceSetupScreen` / `RaceEditScreen`) és 2a (`RaceListScreen`). A
szakasz a migráció haladtával bővül.

### A `SavedMarkPicker` sheet migrációja
- **Mi**: a bója-könyvtár bottom sheet a téma-szintű tokeneket megkapta, az
  elrendezését viszont nem vittük át az 1h kártya-nyelvre.
- **Mikor**: ha a design-dokumentum kap sheet-makettet.
- **Miért nem most**: a lapon nincs sheet-makett, a geometriát pedig nem
  vezetjük le tippből — ez az egész migráció alapszabálya.
- **Hivatkozás**: ADR 0044 D8.

### DDM-előtöltés a koordináta-mezőkben
- **Mi**: a mezők ma `latitude.toString()`-et töltenek (tizedes-fok), a
  makett viszont DDM-et rajzol.
- **Mikor**: önálló `feat(phone)` commit, formázó függvénnyel és teszttel.
- **Miért nem most**: a `ParseGeoAngle` mindhárom alakot érti, tehát ez
  kényelmi kérdés, nem funkcionális hiány — és az előtöltés formátuma a
  `race_form_test` assertjeit is átírná.
- **Hivatkozás**: ADR 0044 (a döntés: az előtöltés marad decimális).

### A `SectionLabel` közös használata a többi képernyőn
- **Mi**: a widget már a közös `apps/phone/lib/widgets/`-ben ül, de ma
  egyetlen fogyasztója van, a bója-szakasz címkéje.
- **Mikor**: az 1g / 1i migrációjával, ha tényleg kell nekik verzál
  szakasz-címke.
- **Miért nem most**: a közösbe emelés megtörtént, a használat viszont az
  első valódi igényre vár — nem tervezünk fogyasztót előre.

### Az `InputDecorationTheme` kiterjesztése a keresőmezőre
- **Mi**: az ADR 0033 v2 befejezett-lista keresőmezője a téma új
  mező-alapértelmezését örökli majd; a kártya-mezőkhöz hasonlóan
  valószínűleg lokális szűkítés kell hozzá (`isDense`, kisebb radius).
- **Mikor**: az ADR 0033 v2 munkájával együtt.
- **Miért nem most**: a keresőmező még nem létezik, a témát pedig nem
  hangoljuk nem létező hívóhelyre.
- **Hivatkozás**: ADR 0044 D3; ADR 0033 v2.

### A `race_edit_screen_test` megnövelt teszt-viewportja
- **Mi**: a teszt `physicalSize`-t állít, hogy a teljes űrlap elférjen.
- **Mikor**: ha a teszt-készlet viewport-kezelését egyben nézzük át.
- **Miért nem most**: az eredeti ok (a mentés gomb csak görgetés után volt
  elérhető) a rögzített akció-sávval megszűnt, a komment javítva — de a
  méret levétele önmagában is elronthat assertokat, tehát nem vak törlés.
- **Hivatkozás**: ADR 0044 D1.

### Az eltelt idő az aktív lajstrom-soron
- **Mi**: a 2a makett `03:12:44` alakban mutatja a futó verseny eltelt
  idejét; a megvalósult sor csak a bója-számot viszi.
- **Mikor**: ha a telefon-lista tényleg kap élő szerepet.
- **Miért nem most**: az adat megvan (`Race.startedAt`), de a kijelzés
  másodpercenként ketyeg, és három dolgot húzna egy ma teljesen statikus
  képernyőre: 1 Hz-es tick-forrást, külön widgetet a szám köré (különben az
  egész `ListView` újraépülne), és a widget-tesztekbe fake órát. Verseny
  közben a telefon zsebben van, az eltelt idő az órán látszik.
- **Hivatkozás**: ADR 0044 D13.

### A `finished_races_sheet.dart` migrációja
- **Mi**: a sheet még `ListTile` + `RaceStatusChip` párost mutat, tehát a
  befejezett lista vizuálisan elvált a lajstromtól.
- **Mikor**: az ADR 0033 v2 munkájával, vagy a következő lista-körben.
- **Miért nem most**: a design-dokumentumban nincs sheet-makett — ugyanaz a
  gát, ami a `SavedMarkPicker`-t is tartja (D8).

### A 2b és 2c lista-irányok
- **Mi**: a design-dokumentum két további irányt is megrajzolt (2b aktív
  műszerfej élő mini-adatokkal, 2c napló-tábla mono dátum-sínnel).
- **Miért nem most**: a 2a irány landolt és on-device igazolt; a másik
  kettő alternatíva volt, nem hátralék.

### A `listMarkCount` ARB-kulcs árván áll
- **Mi**: a régi, kisbetűs `{count} bója` kulcsnak nincs hívója; a
  lajstrom-sor a verzál `listMarkCountCaps`-et használja.
- **Mikor**: önálló `chore(phone)` commit, ha a l10n-t egyben takarítjuk.
- **Miért nem most**: **nem ez a szelet hagyta árván** — a régi lista-sor
  sem hívta (nem volt alcíme), a kulcs leírása viszont alcímnek szánta.
  Külön koncern, külön commit.

### A verzál AppBar-cím csak a home-képernyőn áll
- **Mi**: a home-cím `VERSENYEK` verzál 26; a mélyebb képernyők a
  `screenTitleStyle` 19-esével, rendes kis-nagybetűvel címeznek.
- **Mikor**: a többi képernyő migrációjával, ha az AppBar-nyelvet
  egységesen verzálra visszük.
- **Miért nem most**: a verzál a home hangsúlyát viszi — a
  `homeTitleStyle` eleve azért vált külön a `screenTitleStyle`-tól. A
  mélyebb képernyők verzálozása több ARB-kulcsot és saját on-device kört
  kérne, és nem ez a javítás tárgya volt.
- **Hivatkozás**: ADR 0044 Addendum 2.

---

### A pálya-hossz a státusz-csíkon

**Mi:** a design-lap `8,4 KM` mezője a nem indult és a folyamatban lévő
detail csíkján, a bója-szám mellett.

**Mikor:** ha a domain amúgy is kap egy szár-távolság use case-t.

**Miért:** a bója-számmal ellentétben ez nem a `Race`-ből olvasható ki: a
szomszédos bóják közti haversine-összeg új domain-számítás, saját
tesztekkel. Egy megjelenítési szeletbe nem fér bele.

**Hivatkozás:** ADR 0044 3a, halasztott tételek.

### A menetidő a befejezett csíkon

**Mi:** a design-lap `04:48:12` mezője a befejezett verseny csíkján, a
dátum mellett vagy helyett.

**Mikor:** ha a lajstrom aktív sorára is kell eltelt idő — az már külön
`deferred`-tétel, és a kettő egy formázót használna.

**Miért:** új formázó kellene (`Duration` → `óó:pp:mm`), és a csík jobb
oldalán ma a dátum áll; a kettő együtt szűk helyre kerülne.

**Hivatkozás:** ADR 0044 D21.

### A setup és a detail koordináta-alakja eltér

**Mi:** a `RaceSetupScreen` DDM-alakban veszi fel a koordinátát, a
detail-sor viszont tizedes fokban mutatja (`46.9000, 18.0500`).

**Mikor:** ha a felhasználót zavarja a vízen, vagy ha a DDM-előtöltés
tétele amúgy is elővétetik.

**Miért:** az ADR 0044 D25 szándékosan nem nyúlt a formátumhoz: a váltás
önálló döntés, saját kockázattal és saját tesztekkel, és nincs köze
ahhoz, hogy a sor hogyan néz ki.

**Hivatkozás:** ADR 0044 D25.

**Állapot (U7):** okafogyott. A setup tizedes fokkal tölt elő (a bevitel
mindhárom alakot érti), a részlet az U6 óta tizedes fokot mutat; a kettő
egyezik. A tétel a DDM-előtöltéssel együtt térhet vissza.

### A 60 dp-s sáv-váz közös widgetbe emelése (pontosított feltétel)

**Mi:** a `ListActionBar` és a `DetailActionBar` közös vázának kiemelése.

**Mikor:** ha megjelenik a **harmadik egysoros** fogyasztó.

**Miért:** a korábbi tétel feltétele csak „harmadik fogyasztót" mondott, és
a detail sávja formálisan az lett volna — de az **kétsoros**, és van
kitöltött sora, tehát a közös keret vékonyabb lenne, mint a különbség. A
`FormActionBar` pedig egészen más alak (52 dp, r14, két gomb egy sorban).

**Hivatkozás:** ADR 0044 D30.

### A track-stat formázók egységesítése

**Mi:** a `formatKnots` / `formatDistance` (string, tizedespont) és a
`measureKnots` / `measureDistance` (érték/egység pár, tizedesvessző)
párhuzamosan él.

**Mikor:** ha a megosztható track-kép (ADR 0036) számképét amúgy is
hozzányúljuk.

**Miért:** a régieket ma már csak a `track_export_content.dart` használja.
Az ADR 0036 felülete lezárt, és az **on-device verifikációja még hátra
van** — egy kép számképét nem írjuk át olyankor, amikor a felület
állapotát még nem igazoltuk.

**Hivatkozás:** ADR 0044 D29.

### A post-race szekció kettéválasztása

**Mi:** a `PostRaceAnalysisSection` ma egy widget: track-kártya + stat-sor
(release) **és** a debug-only next-TWA elemzés. A 3a a szekciót a
pálya-lista fölé tette, tehát a debug-elemzés is oda került.

**Mikor:** ha a debug-elemzés a lista alatt kényelmesebb, vagy ha a
track-fejléc önállóan is kellene máshol.

**Miért:** a szétválasztás új widget-határt húz egy 520 soros fájlban, és
a 3a szeletnek nem volt tárgya. Debug-buildben zavaró lehet, release-ben
nem látszik.

**Hivatkozás:** ADR 0044 3a.


## Adatréteg

### A telemetria-flush elkapatlan `SqliteException`-je
- **Mi**: a `TelemetryLoggerImpl._flush` batch-commitja `Unhandled
  Exception`-ként dobja a `SqliteException(5): database is locked` hibát.
- **Mikor**: önálló `fix(data)` commit, teszttel.
- **Miért nem most**: az ADR 0042 UI-munkája közben derült ki, de nincs
  köze hozzá — külön koncern, külön commit.
- **Megjegyzés**: telepítéskor ártalmatlan volt (az előző futás
  háttér-izolátuma még fogta a DB-t), de a vízen ugyanez a lock-ütközés
  előfordulhat a foreground-service és az UI-izolátum között. Egy
  elkapatlan kivétel a telemetria miatt nem dönthet meg semmit: a
  telemetria kényelmi funkció, nem verseny-kritikus.
- **Hivatkozás**: `packages/data/lib/src/persistence/repositories/`
  `telemetry_logger_impl.dart:67`.

### Lassú lista-frissítés nehéz track-olvasás közben
- **Mi**: az R1 on-device próbáján (2026-10-12, Pixel, teljes szezonnyi
  adat) egy verseny közbeni újranyitás után a Versenyek és a napló első
  betöltése lassú, és a részlet „Cél"-ja után a verseny kb. 10 mp múlva
  kerül át a naplóba. A mentés és az értesítés azonnali, DB-hiba nincs a
  logcatben.
- **Mikor**: önálló `perf(data)` / `perf(phone)` szelet a merge után,
  **előbb mérés** (profile build, időbélyeg a lekérdezések köré).
- **Miért nem most**: nem adatvesztés, és a javítás a mérés nélkül csak
  becslés lenne; a felhasználó szerint ráér a merge utánig.
- **Megjegyzés**: a valószínű ok, hogy a UI-izolátum minden
  DB-kérése egy drift-háttérizolátumon, sorban fut, és a
  `RaceRepositoryImpl.watchRaces` versenyenként külön kérdezi a bójákat
  (N+1), így ezek egyenként a nehéz `snapshot_logs`-olvasások
  (részlet-elemzés, `raceLogTrackTotalsProvider`) mögé állnak. Jelöltek:
  a bóják egyetlen lekérdezéssel; külön olvasó kapcsolat a nehéz
  olvasásoknak (WAL). A két izolátum külön kapcsolata és a hiányzó
  `busy_timeout` (fent) a mérésnél szintén nézendő.
- **Hivatkozás**: ADR 0056 „Pontosítás és on-device eredmény (R1)";
  `packages/data/lib/src/persistence/repositories/race_repository_impl.dart`.

## Telefonos UI v1, szabad mód, tervezett verseny (ADR 0054–0056)

A 2026-10-09–10-i tervezésből tudatosan kihagyott tételek.

### Egyszerűsített óranézet szabad módra
- **Mi**: az óra szabad módban (verseny nélkül) ma a versenyképernyőt
  mutatja üres bója-mezőkkel; helyette egy egyszerű nézet: sebesség,
  polár-cél %, szél.
- **Mikor**: a telefonos UI v1 kiadása után, külön ADR-rel vagy az ADR
  0054 addendumával; a `WatchPayload` egy mód-mezőt kap.
- **Miért halasztva**: felhasználói döntés (2026-10-09): „egyelőre a
  versenyképernyő legyen, üres bója-mezőkkel, de jegyezzük fel".
- **Hivatkozás**: ADR 0054 D2; `apps/watch/lib/screens/`.

### Visszaszámláló a rajtig
- **Mi**: visszaszámláló a tervezett rajtig a Műszerek fülön és az órán.
- **Mikor**: ha a vízen hiányzik; az órás része az előző tétellel együtt.
- **Miért halasztva**: felhasználói döntés (2026-10-09): „nem kell".
- **Hivatkozás**: ADR 0055 „Amit nem dönt el".

### Rajtidő-javítás aktív versenyen (visszahívás, késői halasztás)
- **Mi**: egy már (akár automatikusan) elindult verseny `startedAt`-jének
  javítása a telefonon, a track és a telemetria megtartásával.
- **Mikor**: ha az első szezonban előfordul téves automatikus rajt.
- **Miért halasztva**: felhasználói döntés (2026-10-09): v1-ben nem
  kezeljük; a weben utólag javítható.
- **Hivatkozás**: ADR 0055 D8.

### Rajtvonal két ponttal
- **Mi**: a rajthely helyett rajtvonal (rendezőhajó + bója),
  vonaltávolsággal és oldal-jelzéssel.
- **Mikor**: v2.
- **Miért halasztva**: nagyobb munka (geometria, megjelenítés); v1-ben a
  rajthely-pont elég.
- **Hivatkozás**: ADR 0055 „Amit nem dönt el".

### Opcionális rajt előtti rögzítés
- **Mi**: kapcsoló, amivel a rajt előtti szakasz (rajtvonal körüli
  manőverek) is a trackbe és a telemetriába kerül.
- **Mikor**: ha a felhasználó a rajtot elemezni szeretné.
- **Miért halasztva**: a felhasználó kifejezetten azt kérte, hogy a rajt
  előtti rávezetés ne rögzüljön.
- **Hivatkozás**: ADR 0054 D3.

### Háttér-kapcsolódás a WiFi-hálózat figyelésével
- **Mi**: az app akkor is induljon szabad módban, ha a telefon a hajó
  WiFi-jére lép, és az app épp nincs előtérben.
- **Mikor**: ha az app-nyitásos próba a gyakorlatban kevés.
- **Miért halasztva**: felhasználói döntés (az app-nyitásos változat);
  háttér-jogosultság és platformkód kellene hozzá.
- **Hivatkozás**: ADR 0054 D4.

### GPS-idő ritkítása szabad módban
- **Mi**: szabad módban a service GPS-ideje ritkábban vagy egyáltalán
  nem fut.
- **Mikor**: az első vízi akkumulátor-mérés után, ha indokolt.
- **Miért halasztva**: előbb mérni kell (`adb shell dumpsys
  batterystats`).
- **Hivatkozás**: ADR 0054 D8.

### Tervezett rajt és rajthely a weben
- **Mi**: a webes részlet és lista mutassa a tervezett rajtot és a
  rajthelyet.
- **Mikor**: a telefonos UI v1 kiadása után.
- **Miért halasztva**: a mezők a v6-os sémával a szerverre is átjönnek,
  de a web v1-ben nem mutatja őket.
- **Hivatkozás**: ADR 0055 D4.

### Fok-perces koordináta-bevitel a RaceSetupban
- **Mi**: a bója- és rajthely-koordináta fok-percben is beírható legyen
  (a versenykiírások jellemzően így adják meg).
- **Mikor**: a „DDM-előtöltés a koordináta-mezőkben" tétellel együtt.
- **Miért halasztva**: felhasználói döntés (2026-10-10): a bevitel marad
  a tizedes fok.
- **Hivatkozás**: ADR 0056; `docs/design/phone-ui-v1.md` §5.

### Futó verseny elvetése
- **Mi**: egy tévesen indított, futó verseny törlése a telefonon, az
  engine-ből való elengedéssel (`discard` parancs), cél nélkül.
- **Mikor**: ha a vízen előfordul, hogy egy versenyt cél nélkül kell
  eldobni.
- **Miért halasztva**: felhasználói döntés (2026-10-12): futó versenyen
  nincs kuka, előbb a Cél zárja le, utána törölhető.
- **Hivatkozás**: ADR 0056 D6 és „Pontosítás a kód után (U8)"; ADR 0054
  D6.

---

## Telefon: platform-viselkedés

### Beragadó ablak háttérbe menés után nyitott billentyűzettel
- **Mi**: ha egy szövegmező fókuszban van és a billentyűzet nyitva, a
  Home gombbal háttérbe tett app visszatéréskor a billentyűzet nélkül is
  összenyomott elrendezést mutat, és ez minden képernyőre átöröklődik
  (2026-08-17-én a RaceSetupon és a verseny-listán látva).
- **Mikor**: `docs/PLAN.md` Blokk U (U.1).
- **Miért halasztva**: felhasználói döntés („nem olyan hatalmas hiba");
  előbb reprodukció a mai kódon, utána mitigáció.
- **Hivatkozás**: `docs/otlet-leltar-2026-09-20.md` §1 (tünet,
  hipotézis: beragadt `MediaQuery.viewInsets.bottom`; a javasolt út a
  fókusz elvétele `AppLifecycleState.paused`-kor egy app-szintű
  `WidgetsBindingObserver`-rel, widget-teszttel);
  `apps/phone/lib/app/app.dart`.

## Webes archívum

### Akadásmentes, 120 Hz-es görgetés telefonon
- **Mi**: a Chrome androidon a lap saját rajzolását 60-ra korlátozza,
  amint az ujj felemelkedik. Van rá kerülőút (egy worker üteme). Előtte
  újra mérni kell a telefonon, a mostani javításokkal.
- **Mikor**: a telefonos nézet szeletei után, felhasználói jelzésre.
- **Miért halasztva**: az első javítások után nem lett szemre simább, és a
  kerülőút nem dokumentált viselkedésre épül. A képernyők előbbre valók.
- **Hivatkozás**: ADR 0062 D4.

---

## Done

Itt jelennek meg a már bekerült item-ek a kapcsolódó commit hash-csel,
amíg törölhetőek (git history úgyis megtartja).

_(Még nincs done item — első bejegyzések a fenti item-ek lezárásánál
kerülnek ide.)_

---

## Done

### Angle és Bearing aritmetikai operátorok — `4b9b152`
- **Mi**: `Angle` `+`, `-`, unary `-` operator overload; `Bearing -
  Bearing = Angle` (signed shortest-path, reference-assert); `Bearing +
  Angle = Bearing` (reference-preserving modulo 360 wrap).
- **Hol**: `feat(domain): add Angle/Bearing arithmetic operators`.

### `Bearing.true_` és `Bearing.magnetic_` convenience constructor-ok — `4b9b152`
- **Mi**: const named ctor shorthand-ek a `Bearing`-en, csak
  degrees-szel; a reference implicit (`true_` →
  `BearingReference.trueNorth`, `magnetic_` →
  `BearingReference.magneticNorth`). Default ctor szemantika: nincs
  validáció, nincs normalize.
- **Hol**: ugyanazon commit.

### Automatikus éjszakai mód az órán (ADR 0039) — `fb09ec6`…`a337d8c`
- **Mi**: napnyugtakor automatikusan váltó éjszakai téma az órán: NOAA
  nap-idő számítás a `shared`-ben, vörös-narancs szöveg-rámpa, additív
  `onCritical` token, és tompított jel-színek (Addendum 1).
- **Hol**: hét commit, `fb09ec6` … `a337d8c`; docs + `shared` + `watch`,
  huszonkilenc új teszttel, kétszer on-device igazolva.

### Foretack design-rendszer és az 1c élő képernyő (ADR 0041 + 0042) — `6cdc657`…`87428ac`
- **Mi**: app-szintű paletta és tipográfia nyolc bundle-ölt fonttal, majd a
  `LiveRaceScreen` átépítése az 1c műszer-oszlop elrendezésre: méret-lépcsős
  fő oszlop, fix 132 dp-s adatsín cellánkénti `FittedBox`-szal,
  `CustomPainter` nyilak, kontúros TARTOTT / ELAVULT pillek, és a
  palettához kötött kapcsolat-jelző (a zöld kizárólag starboard marad).
- **Hol**: a `feature/ui-redesign` branch commitjai, `6cdc657` … `87428ac`;
  két ADR, öt új widget, három törölt, négy új teszt-fájl, egy on-device
  javítókör.

### A UI-oldali második TCP-kliens és a kettős telemetria-írás — `dfedfa5`
- **Mi**: a `telemetryLoggerProvider` törölve. Az ADR 0017 D8 óta a
  telemetriát az engine írja; a provider a UI-izolátumban egy második
  gateway-kapcsolaton át minden nyers sort másodszor is beírt. A
  2026-09-30-i DB-ben a 14 versenyből a sorok ~30%-a duplikátum.
- **Hol**: `fix(phone): stop double-logging telemetry from the UI isolate`.
  A már rögzített duplikátumok maradnak; a `database is locked`
  elkapatlan kivétele (Adatréteg) külön tétel marad.
