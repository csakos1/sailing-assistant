# ADR 0061 — Az archívum telefonos böngészőben

## Státusz

Elfogadva — 2026-12-26. Implementálás alatt, a „Szeletek" sorrendjében.
A T1–T4 élesítve: 2026-12-26, a `main`-ről (`3b1ff07`). A T5 a `main`-en
(`aaf2413`), a T6 kész a `feature/web-mobile-polar` ágon.

A döntések egy része felhasználói döntés, más része Claude javaslata. A
javaslatokat a pontok „(javaslat)" jelzéssel hordozzák.

## Kontextus

A csapat a közös jelszóval (ADR 0060) főleg telefonról nézi az archívumot.
A web eddig asztali böngészőre készült: a legkisebb támogatott ablak 800
px volt (ADR 0049 Addendum 5 W3).

Verifikált tények egy 440 px széles iPhone-ról (2026-12-25, tulajdonosként)
és a kódból:

1. **Napló, fejléc:** a feliratos gombok kilógnak. A cím eltűnik, a
   Feltöltés levágódik, a fiókmenü pedig nem érhető el, így kijelentkezni
   sem lehet.
2. **Napló, a lista fölött** 248 px nem görög el, az évkönyv gombjával kb.
   310. Ez a látható terület több mint harmada.
3. **Évsáv:** az évek több sorba törnek; az „ÖSSZES" a második sorba
   csúszik, előtte egy árva elválasztóval.
4. **Táblázat nézet:** a rögzített Dátum + Verseny blokk 341 px, a többi
   oszlopnak kb. 60 marad.
5. **Részletező:** a polár nagy számai, az ötcellás polár-csík és a
   négycellás idő-csík egymásra ír vagy levágódik.
6. **Statisztika:** a polár-táblázatban a versenyek neve nulla széles,
   vagyis nem látszik; az uralkodó szélirány levágódik. Az éremtábla fix
   oszlopai kb. 530 px-t kérnek.
7. **Belépő oldal:** a QR van felül, pedig a telefon a saját képernyőjét
   nem tudja beolvasni.
8. **Fekve** egy telefon 800–960 px széles, de csak 350–440 magas: a
   széles nézet elfér, a nem görgő fejléc viszont alig hagy helyet a
   listának.

## Döntések

### D1 — Mikor telefonos a nézet

- **600 px-nél keskenyebb ablakban** (felhasználói döntés).
- **Vagy 500 px-nél alacsonyabb ablakban** (javaslat): így egy elfordított
  telefon ugyanazt a nézetet mutatja (8. tény). Egy ilyen alacsony asztali
  ablak ritka, és ott is használható marad.
- Az ablak mérete dönt, nem az eszköz fajtája. A szabály egy helyen él, a
  `WebLayout`-ban; a képernyők csak azt kérdezik.
- A széles nézet nem változik. 600 és 800 px között is az érvényes.

### D2 — Először az olvasó nézetek (felhasználói döntés)

A belépő oldal, a napló, a részletező, a térkép és a statisztika. A
szerkesztők elérhetők maradnak a mai elrendezésükkel; a telefonos
változatukról a végén külön döntünk.

### D3 — A napló fejléce (felhasználói döntés)

> **Módosította az Addendum 1 (H1):** a Statisztika gombja feliratos marad.

- A cím, a Statisztika ikonja, a fiók ikonja, és a tulajdonosnak egy ⋮
  menü: Export, Új verseny, Feltöltés.
- A csapatnál nincs ⋮ menü.

### D4 — Telefonon csak lista van (felhasználói döntés)

- A táblázat és a nézetváltó nem látszik.
- A választott nézet megmarad: ha az ablak újra széles, a táblázat
  visszajön (javaslat).

### D5 — A fejléc elgörög (felhasználói döntés)

A naplón és a Statisztikán csak az AppBar marad fent. Az évkönyv gombja,
az évsáv és a stat-csík a tartalommal együtt görög.

### D6 — Az évsáv (javaslat)

- Az évek sorrendje és a helyben megnövő kiválasztott év marad (ADR 0048
  Addendum 7 N1). Ha nem férnek el egymás mellett, több sorba törnek.
- Az „ÖSSZES" a versenyszám sorában, a jobb szélen áll. Így nem csúszik
  egyedül új sorba, és az elválasztó sem kell.

### D7 — A belépő oldal (felhasználói döntés; a részletek javaslat)

- Felül a jelszómező, a felirata „JELSZÓ" (a „VAGY" itt félrevezetne).
- Alatta egy link, „Belépés QR-kóddal". Megnyomva a QR ugyanott
  megjelenik, a mai állapotaival.
- Amíg a QR rejtve van, a web nem nyit belépési kérést a szerveren.
- A mező továbbra sem kér magától fókuszt: a billentyűzet eltakarná a lap
  felét, mielőtt bárki elolvasná.

### D8 — A részletező (felhasználói döntés; a részletek javaslat)

- **Polár:** a szezonbeli rang külön sorban, alatta az átlag és a medián
  egymás mellett.
- **Csíkok:** egy sorban legfeljebb három cella. Az ötcellás polár-csík
  két sorba kerül (három, majd két cella), a YS-szám és a hivatalos idők
  2 × 2 elrendezésbe.
- **Térkép:** az ablak magasságának fele, legalább 240 és legfeljebb 560
  px. Továbbra is gesztus nélküli kártya, koppintásra teljes képernyős.

### D9 — A Statisztika (felhasználói döntés; a részletek javaslat)

- **Éremtábla:** évenként két sor. Felül az év, az indulások és a dobogós
  versenyek az arányukkal, alul az osztály- és az abszolút érmek. A termés
  vitorlái elmaradnak: ugyanazt mutatják, mint az érmek számai.
- **Az évad nagy számai** kisebb betétet kapnak; 360 px-en a „100%" is
  elfér.
- **Osztályban, Abszolút:** a százalék mellől az „a N indulásból" elmarad,
  a versenyszám a csíkban áll.
- **A pálya mutatói** két oszlopban állnak, nem háromban.

### D10 — A polár-táblázat (felhasználói döntés)

- Soronként két sor: felül a rang és a verseny neve, alul az átlag, a
  medián és a „90% felett".
- A többi mutató egy koppintásra van, a verseny részletezőjén.
- Az évenkénti táblázat ugyanez, a rang és a név helyén az évszám és a
  versenyszám.
- Vízszintes görgetés nincs.

### D11 — Érintés (javaslat)

Telefonos nézetben minden koppintható elem legalább 48 px magas: a
fejléc ikonjai, az évek, a menüsorok.

### D12 — Tesztek (javaslat)

- **Méretek:** 360 × 740, 412 × 915, 440 × 956 és fekve 915 × 412. A
  túlcsordulás a widget-tesztben magától hiba.
- **Valódi betűk:** a tesztkörnyezet betűje minden jelet 1 em szélesre
  rajzol (ADR 0048 Addendum 8 Q5), ezért ezek a tesztek az app betűit
  töltik be a `FontManifest.json`-ból.
- A széles nézet meglévő tesztjei változatlanul zöldek.

### D13 — Minden UI-szelet előtt kép (felhasználói döntés)

A kép az app betűivel és színeivel készül; a kód csak a jóváhagyása után.
Ha a kép egy fenti részletet módosít, azt ez az ADR rögzíti, addendumban.

## Mit ír felül

Mindegyiket csak a telefonos nézetben; a széles nézetben érvényben
maradnak.

- **ADR 0049 Addendum 5 W3:** a 800 px-es legkisebb ablak és a „mobil
  nézet nincs".
- **ADR 0047 Addendum 4 E4** és az `ARCHITECTURE.md` 20.4: a térkép fix
  560 px-es magassága.
- **ADR 0048 Addendum 5 L1:** a stat-csík rögzített helye.
- **ADR 0048 Addendum 8 Q2–Q4:** a nézetváltó és a feliratos gombok.
- **ADR 0049 Addendum 2 R3** (az éremtábla oszlopai) és **Addendum 5** (a
  polár-táblázat rácsa).
- **ADR 0060 D6:** a QR felül, alatta a jelszó.

## Szeletek

| # | Commit-scope | Tartalom |
|---|---|---|
| T1 | `docs(adr)` | ez az ADR, az `ARCHITECTURE.md` és a `PLAN.md` szinkronja |
| T2 | `feat(web)` | a határ, a belépő oldal, a napló fejléce, a betűk a tesztekben |
| T3 | `feat(web)` | a görgő fejléc, az évsáv, a lista |
| T4 | `feat(web)` | a részletező és a térkép |
| T5 | `feat(web)` | a Statisztika: évad, éremtábla, pálya |
| T6 | `feat(web)` | a polár-táblázat |
| T7 | — | (ha kell) a szerkesztők, külön döntéssel |

## Következmények

- A képernyőknek két elrendezésük lesz; egy új elemnél mindkettőt nézni
  kell.
- Az évek P90, P99, „legjobb 5 mp" és „100% felett" értéke telefonon nem
  látszik; ehhez széles ablak kell.
- A `foretack_ui` közös widgetjei közül csak az évsáv változik, azt a
  telefonos app nem használja.

## Amit ez az ADR NEM dönt el

- A szerkesztők telefonos elrendezését (T7).
- Az iPhone felső sávjának színét. Az iOS 26 a lap hátteréből veszi, ezért
  egy árnyalattal sötétebb a fejlécnél; valódi készüléken kell kipróbálni.
- A kezdőképernyőről külön ablakban nyíló változatot (manifest).

## Addendum 1 — A látványterv után (2026-12-26)

A napló és a belépő oldal képét a felhasználó egy változtatással hagyta
jóvá.

### H1 — A Statisztika felirata marad (felhasználói döntés)

- Telefonon is ikon és felirat, ahogy a csapat ma látja.
- A fejléc sorrendje: cím, Statisztika, fiók ikonja, és a tulajdonosnak a
  ⋮ menü.
- Tulajdonosként egy 360 px széles ablakban is elfér, a cím levágása
  nélkül; ezt valódi betűkkel futó teszt őrzi.

### H2 — A T2 kódjának részletei (javaslat)

- **A szabály neve `WebLayout.isPhone`.** Csak az ablak méretét nézi.
- **A fejléc gombjai a `LogAppBarActions`-ben** vannak, mindkét nézeté. A
  név-menü és a ⋮ menü közös dobozt és sort használ (`app_bar_menu.dart`);
  telefonon a menü jobb széle a gombéhoz igazodik.
- **Érintés (D11):** a gombok képe 36 px marad, a koppintható területük
  telefonon 48.
- **A QR a `CollapsedQrSignIn` mögött** van. Megnyitás után nincs
  visszacsukó link.
- **A beírt jelszó megmarad,** ha az ablak átméretezve nézetet vált.
- **Üres naplóban** a tulajdonos Feltöltése telefonon is a ⋮ menüben áll,
  nem külön gombként.

## Addendum 2 — A T3 kódjának részletei (2026-12-26)

A görgő fejléc, az évsáv és a lista a jóváhagyott kép szerint készült. A
részletek javaslatok.

- **Egy közös váz:** a napló és a Statisztika is a `WebHeaderBody`-t
  használja. A széles nézetben a fejléc áll, telefonon a listával görög
  (D5).
- **A fejléc sávjai** görgetve is az ablak teljes szélességét kapják
  (`WebScrollColumn.header`). Enélkül egy elfordított telefonon, ahol az
  ablak szélesebb a 880 px-es oszlopnál, a hátterük nem érne a szélekig.
- **Az évválasztó egy widget marad,** `isPhoneLayout` kapcsolóval. Az évek
  viselkedése (sorrend, helyben növés, animáció) így nem válhat szét.
- **Érintés (D11):** minden év és az „ÖSSZES" teljes, 48 px magas cellája
  koppintható, nem csak a szám.
- **Tördelés:** hat szezonnál az évek 440 px-en egy sorba férnek, 412 és
  360 px-en kettőbe törnek. A következő szezonnal ez 440 px-en is előjön.

## Addendum 3 — A T4 kódjának részletei (2026-12-26)

A részletező a jóváhagyott kép szerint készült (D8). A részletek
javaslatok.

- **Tördelés a hívónál:** a stat-csík a telefonos appé is, ezért nem az
  változott. A `StatsStripRows` telefonon több csíkba osztja a cellákat;
  egy csonka utolsó sor cellái is kitöltik a szélességet.
- **A helyezések** legfeljebb hárman vannak, azok egy sorban maradnak.
- **A polár nagy számai** telefonon kisebb jobb betétet kapnak: 360 px-en
  a „103,1 %" így fér el a fél képernyős cellában. A számok mérete nem
  változik.
- **A térkép magassága** a `WebLayout.mapHeightOf`-ból jön. Elfordítva az
  ablak fele 206 px volna, ott a 240-es alsó határ él.

## Addendum 4 — A T5 kódjának részletei (2026-12-26)

A Statisztika a jóváhagyott kép szerint készült (D9). A részletek
javaslatok.

- **Éremtábla:** egy év két sor, két egyforma féllel. Felül az év, mellette
  az indulások és a dobogós versenyek; alul az osztály- és az abszolút
  érmek. A fejléc ugyanezt a rácsot kapja, így minden szám a saját címe
  alatt áll.
- **Az évad nagy számai:** az arány cellája a másik kettőnél szélesebb, így
  a „100%" 360 px-en is elfér, kisebb betű nélkül.
- **Egyformán gyakori szélirányok:** a „NyDNy / NyÉNy" 360 px-en két
  oszlopban sem fér egy sorba; ilyenkor két sorba törik. A széles nézetben
  is így viselkedik, ott eddig levágódott volna.
- **A polár-táblázat** a T6-ig a mai elrendezésével látszik.

## Addendum 5 — A T6 kódjának részletei (2026-12-26)

A polár-táblázat telefonon a jóváhagyott kép („A" változat) szerint készült
(D10).

- **Külön widget:** a `PolarTable` telefonon a `PolarPhoneTable`-t adja
  vissza. A sorok tartalma (`PolarTableLine`) közös, így a két nézet
  szövege nem válhat szét; a széles rács nem változott.
- **A dátum marad** (felhasználói döntés a képről): a név sorában, a jobb
  szélen. A közelítő verseny jele (≈) elé kerül.
- **A mini sáv kimarad** (felhasználói döntés a képről): a „90% felett"
  számként is ott áll.
- **A menetidő kimarad** (javaslat): a D10 három számot kér, a menetidő a
  részletezőn látszik.
- **Mutatók nélkül** a számok helyén az ok áll („kevés adat", „még nincs
  számolva"); ha nincs ok, három hiányjel.
- **Az összesítők** neve a bal szélen kezdődik, a számaik a többi sor
  oszlopaiban állnak.
- **A magyarázó súgók** (RANG, ≈) telefonon hosszú nyomásra jönnek elő.
