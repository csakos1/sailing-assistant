# ADR 0059 — A Lola évkönyve az archívum belépése mögött

## Státusz

Elfogadva — 2026-12-25. Implementálva: a `feature/yearbook` ágon.
Élesítve: még nem.

A döntések egy része felhasználói döntés, más része Claude javaslata. A
javaslatokat a pontok „(javaslat)" jelzéssel hordozzák.

## Kontextus

Elkészült a hajó 2026-os évkönyvének webes változata: 25 statikus
HTML-lap, 457 fájl, ~80 MB. Külön projektben készül, a tartalma nem része
ennek a repónak. Csak a csapatnak szól, ezért belépés nélkül sem a lapok,
sem a képek és az adatfájlok nem érhetők el. A felhasználó az archívumból
akarja megnyitni, második jelszó nélkül.

Verifikált tények:

1. A session-cookie `__Host-` előtagú, `Path=/`, `SameSite=Strict` (ADR
   0051 D5): aldomainre nem megy át, más oldalról indított navigációval
   sem.
2. A legénység csak az androidos appal tud belépni az archívumba; webes
   jelszava és helyreállító kódja csak a tulajdonosnak van. Az iPhone-os
   tagoknak így nincs belépésük.
3. A 25 lapból 23-ban beágyazott script van; az archívum CSP-je (ADR 0052
   D6) ezeket tiltaná.
4. A `GET /api/auth/me` érvényes munkamenetre `200`, különben `401`. Ha
   van `Authorization` fejléc, eszköz-tokennek veszi, és a cookie-t meg
   sem nézi.
5. A `caddy run --environ` (a csomag systemd-unitja) induláskor a
   naplóba írja a környezeti változókat.
6. A Caddyben egy `header` blokk, amelyben törlés (`-Server`) van, a
   válasz írásakor fut, ezért felülírja a belső `handle`-ök fejléceit.

## Döntések

### D1 — Az évkönyv a VPS-en él, a repóban csak a kiszolgálása (javaslat)

A lapok a `/srv/evkonyv/oldal`-ban vannak, a szerver-kiadástól
függetlenül (az ADR 0053 D4 mintája). A repóba nem kerülnek: nagyok, és a
repó publikus. A repó a Caddy-útvonalat, a telepítést és a gombot
tartalmazza.

### D2 — Cím: `/evkonyv/` az archívum originjén (felhasználói döntés)

Csak itt megy át a munkamenet (1. tény). Az elvetett alternatíva egy
külön aldomain saját jelszóval: jobban elválasztja a kettőt, de az
archívumból is második belépést kér.

**Ára:** az évkönyv scriptjei az archívum originjén futnak. A tartalom
saját, statikus, felhasználói bemenet és külső forrás nincs benne, ezért
ez elfogadott. Idegen eredetű lap ide nem kerülhet.

### D3 — Két belépés (felhasználói döntés; a részletek javaslat)

> **Felülírta az ADR 0060 D7** (2026-12-25): külön jelszó nincs, belépés
> nélkül a lap a belépő oldalra visz. Az alábbi a kiváltott megoldás.

- **Munkamenettel** (tulajdonos és legénység) azonnal megnyílik. A Caddy
  minden kérésnél, a képeknél is, a `GET /api/auth/me`-t kérdezi.
- **Munkamenet nélkül** vagy lejárt munkamenettel a közös jelszót kéri
  (`basic_auth`, felhasználó: `lola`). Ez csak az évkönyvet nyitja.
- A Caddy csak akkor kérdezi a szervert, ha van session-cookie. A
  jelszavas belépés így egy leállt szervernél is működik.
- Az `Authorization` fejléc nem jut el a szerverhez (4. tény).
- **A lenyomat** a VPS-en, az `/etc/caddy/evkonyv.users` fájlban van
  (`root:caddy`, `0640`), a Caddyfile importálja. Környezeti változó az
  5. tény miatt nem jó. A `bootstrap.sh` hozza létre egy véletlen, sehol
  ki nem írt jelszóval: beállítás előtt zárt, és egy friss telepítés sem
  akad el a hiányzó fájlon.
- **Ismert korlát:** más oldalról (pl. a webes Messengerből) nyitva a
  link belépve is a jelszót kéri, mert a `Strict` cookie nem megy át. A
  D5 gombja ezt nem érinti.

### D4 — A CSP útvonalanként (javaslat)

Az archívum CSP-je nem változik, de csak az `/evkonyv/`-on kívül
érvényes. Az évkönyvé saját: `'unsafe-inline'` script és stílus, külső
forrás nélkül. A többi biztonsági fejléc közös.

### D5 — A gomb a naplón (felhasználói döntés; a részletek javaslat)

- **Hely:** a napló AppBarja és évsávja között, a tartalom teljes
  szélességében, 48 px magasan. Mindkét szerep látja. Üres naplónál
  nincs.
- **Stílus:** szándékosan nem az archívumé, hanem az évkönyvé, hogy
  kitűnjön: narancs háttér, a borító „LOLA ÉVKÖNYV 2026" felirata és
  sötétkék „Lapozz bele" doboza. Az értékek a `YearbookStyle`-ban élnek,
  nem a `foretack_ui`-ban; a design-rendszer nem bővül.
- **Betű:** a Saira (OFL), ahogy az évkönyvben. Két statikus példány a
  `@fontsource-variable/saira` 6.0.0-ból (`wght` 600 / `wdth` 100, és
  `wght` 900 / `wdth` 75), magyar karakterkészletre szűkítve, 16 KB
  darabonként. Az `apps/web` assetje, mert csak a web használja.
- **Új lapon nyit:** az évkönyvben sok lapozás van, visszafelé a
  böngésző végigmenne rajtuk, és az archívum újratöltődne.
- Keskeny ablakban a cím kicsinyül, nem vágódik le.

## Szeletek

| # | Commit-scope | Tartalom |
|---|---|---|
| Y1 | `docs(adr)` | ez az ADR, az `ARCHITECTURE.md` és a `design-system.md` szinkronja |
| Y2 | `chore(deploy)` | a Caddy-útvonal, a `bootstrap.sh`, a README 16. fejezete |
| Y3 | `feat(web)` | a gomb, a betű, a tesztek |
| — | — | a felhasználó: `--config-only`, feltöltés, jelszó, ellenőrzés, szerver-kiadás |

A sorrend szándékos: a gomb csak akkor megy ki, amikor az évkönyv már
elérhető.

## Következmények

- Az évkönyv nincs a VPS mentésében; a forrása a saját csomagja. Egy új
  VPS-en a `deploy/README.md` 16. fejezete szerint kerül vissza.
- Az évkönyv olvasása is életben tartja a munkamenetet (a 7 napos tétlen
  lejárat a `/me` hívásaival csúszik).
- Lokális fejlesztésnél (`tools/dev/Caddyfile`) az útvonal nincs meg, a
  gomb a Flutter dev-szerverére visz.

## Amit ez az ADR NEM dönt el

- Az évkönyvek évenkénti listáját: a gomb és az útvonal egyetlen,
  2026-os évkönyvről szól.
- Egy vissza-linket az évkönyvből az archívumba.
