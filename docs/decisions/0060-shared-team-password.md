# ADR 0060 — Közös jelszó a csapatnak a weben

## Státusz

Elfogadva — 2026-12-25. Implementálva: a `feature/yearbook` ágon.
Élesítve: 2026-12-26, a `main`-ről (`b13c43f`).

A döntések egy része felhasználói döntés, más része Claude javaslata. A
javaslatokat a pontok „(javaslat)" jelzéssel hordozzák.

## Kontextus

A felhasználó az archívumot és az évkönyvet (ADR 0059) az egész csapattal
meg akarja osztani, egy oldalon és egy jelszóval. Az ADR 0051 szerint
belépni csak az androidos appal, tagonként jóváhagyva lehet; a legénység
nagy részének nincs appja, az iPhone-osoknak nem is lehet. Az ADR 0059
közös jelszava csak az évkönyvet nyitotta volna.

Verifikált tények:

1. A `users` táblában minden fióknak lehet jelszó-hash-e; ma csak az
   `owner`-é van kitöltve. A `crew` fiókok jelszó nélküliek.
2. A `crew` a szerveren csak `GET`-et és `HEAD`-et kap, az exportot nem
   (`archive_access_guard.dart`).
3. Minden belépés egy munkamenet-sort és egy belépési eseményt ír
   (IP-cím, ország, város, böngésző, OS, idő). Az élő munkameneteket az
   `owner` a telefon „Webes belépések" képernyőjén fiókonként látja, és
   kiléptetheti.
4. A tartalék belépés hibaszámlálója egyetlen, közös (ADR 0051 D8): öt
   hibás próba mindenkinek letiltja a jelszavas belépést.
5. Minden jelszavas belépés gyanúsnak számít, és a szalagra kerül (K9).

## Döntések

### D1 — Egy közös fiók, `crew` szereppel (felhasználói döntés)

- A csapat egyetlen fiókot használ, a neve **„Fiók"**; a weben a jobb
  felső sarokban ez látszik.
- Szerepe `crew`: a naplót, a versenyeket, a térképet, a statisztikát és
  az évkönyvet látja; szerkeszteni, feltölteni, törölni és exportálni nem
  tud. Ezt a szerver tartatja be.
- Új oszlop nincs, így migráció és app-frissítés sem kell: a közös fiók az
  egyetlen `crew` fiók, amelynek jelszava van (`AuthUser.isShared`).
- Telefon nem csatlakozhat hozzá (`NotAllowed`): a telefon belépéseket
  hagy jóvá, és itt nem tudni, kinek a nevében.

### D2 — Ugyanaz a mező (javaslat)

- A `POST /api/auth/fallback-login` előbb a közös jelszót nézi, utána az
  `owner` jelszavát és kódjait. Új végpont nincs.
- Egy sikertelen próba mindig két argon2id-ellenőrzés és egy
  kód-keresés; az idő így nem árulja el, van-e közös fiók.
- Ha a két jelszó egyezne, a kevesebb jogú fiók nyílik meg. A D3
  parancsa az egyezést eleve elutasítja.

### D3 — Beállítás a VPS-en (javaslat)

- `set_shared_password --auth-db <útvonal>`: kétszer kéri, nem látszik,
  kapcsolóként nem adható meg. Legalább 12 karakter.
- Az első futás létrehozza a fiókot, a többi jelszót cserél. **A csere
  minden munkamenetet lezár**, amely a közös jelszóval nyílt: így zárható
  ki, aki már nem tartozik a csapathoz.
- Azonnali letiltás: a fiók eltávolítása a telefon „Legénység"
  képernyőjén; a jelszó és a munkamenetek vele vesznek.

### D4 — Várakozás hálózatonként (felhasználói jóváhagyással)

- Az ötödik egymást követő hiba utáni várakozás (1 perctől 1 óráig) az
  adott hálózatra szól, nem mindenkire. IPv6-nál a hálózat a cím első 64
  bitje, mert egy előfizető ezen belül szabadon vált címet.
- Marad a hálózatonként óránként 20 próba, és új korlát: **minden
  hálózatról együtt óránként 100**. Ez fogja meg a sok címről jövő
  próbálgatást.
- **Ára:** aki sok címről óránként 100 próbát küld, a jelszavas belépést
  mindenkinek letilthatja. A QR-belépés és a már nyitott munkamenetek
  ettől függetlenek. Eddig ehhez öt próba is elég volt.

### D5 — Napló a belépésekről (felhasználói döntés)

- A közös jelszavas belépések ugyanúgy naplózódnak, mint a többi (3.
  tény), „Fiók" néven, `JELSZÓ` jelöléssel. Azt, hogy **ki** lépett be, a
  jelszó nem mondja meg; az eszköz, a hely és az idő látszik.
- Nem gyanúsak: a jelszó itt a szokásos út, és minden belépés szalagot
  dobna az `owner` telefonján.
- A telefon az élő munkameneteket mutatja; a kiléptetetteket és
  lejártakat 30 napig az `auth.sqlite` `login_events` táblája őrzi
  (`deploy/README.md` 17.3).

### D6 — A belépő oldal (felhasználói döntés)

> **Telefonos nézetben felülírta az ADR 0061 D7** (2026-12-26): ott a
> jelszómező áll felül, a QR egy link mögött.

- A QR-kód és alatta a jelszómező egy oldalon, külön gomb vagy lapváltás
  nélkül. A mező felirata „VAGY JELSZÓVAL"; a helyreállító kódot is
  fogadja, de ezt nem írja ki, mert csak az `owner`-nek szól.
- A mező nem kér magától fókuszt: alacsony ablakban a lap odagörgetne, és
  a QR kicsúszna.

### D7 — Az évkönyvnek nincs külön jelszava (javaslat)

- Munkamenet nélkül az `/evkonyv/` lapjai a belépő oldalra visznek
  (`302`), a képek és az adatfájlok `401`-et adnak. A `basic_auth` és a
  jelszófájlja megszűnik; vele a beépített böngészők (pl. Messenger)
  gondja is, amelyek a jelszóablakot nem kezelik.
- Belépve, de más oldalról jövő linkkel a `Strict` cookie nem megy át: az
  évkönyv helyett a napló nyílik meg, bejelentkezve, tetején a gombbal.

## Mit ír felül

- **ADR 0051 D6** („csak az `owner`-nek van tartalék belépése"): a közös
  fióknak is van jelszava. A tagoknak továbbra sincs.
- **ADR 0051 D8:** a várakozás fiók-szintű helyett hálózat-szintű (D4).
- **ADR 0051 K9:** a jelszavas belépés a közös fióknál nem gyanús (D5).
- **ADR 0059 D3:** a két belépés helyett egy (D7).

## Szeletek

| # | Commit-scope | Tartalom |
|---|---|---|
| K1 | `docs(adr)` | ez az ADR, az `ARCHITECTURE.md` szinkronja |
| K2 | `feat(web_server)` | a közös fiók, a parancs, a korlátok, a tesztek |
| K3 | `feat(web)` | a belépő oldal |
| K4 | `chore(deploy)` | az évkönyv a belépő oldalra visz; a CLI a kiadásban; a README 16–17. fejezete |
| — | — | a felhasználó: PR, kiadás, `--config-only`, a jelszó beállítása |

## Következmények

- **A jelszó továbbadható.** Aki megkapja, 2021 óta minden versenyt lát,
  GPS-nyomvonallal. Ez a felhasználó tudatos döntése; ellene a jelszócsere
  véd.
- Egy munkamenet 7 nap tétlenségig, legfeljebb 90 napig él (ADR 0051 D5);
  a csapattag ezen belül nem ír be újra jelszót.
- Egy sikertelen próba kétszer annyi processzoridő a VPS-en, mint eddig;
  a D4 korlátai ezt is fékezik.

## Amit ez az ADR NEM dönt el

- Személyes jelszót a tagoknak, vagy nevet a közös belépéshez.
- A belépési napló megjelenítését az appban a kiléptetés után is.
