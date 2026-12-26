# ADR 0062 — Akadásmentes görgetés a webes archívumban

## Státusz

Elfogadva — 2026-12-26. Implementálva és élesítve: 2026-12-26, a `main`-ről
(`3b1ff07`). A D4 elhalasztva (felhasználói döntés).

A döntések egy része felhasználói döntés, más része Claude javaslata. A
javaslatokat a pontok „(javaslat)" jelzéssel hordozzák.

## Kontextus

A felhasználó kérése: a telefonon görgetéskor akadozik az oldal; legyen
akadásmentes, ha lehet, 120 Hz-en. Chrome-ban és Firefoxban is, folyamatosan
látszik, a részletezőn és a Statisztikán a legrosszabb. 120 Hz-en egy
képkockára 8,3 ms jut.

### Mérés a felhasználó telefonján (2026-12-26)

120 Hz-es androidos telefon, kitalált adatok, az éles CSP. Kirajzolt
képkocka másodpercenként; zárójelben a 25 ms fölötti képkockák száma
másodpercenként.

| Változat | Böngésző | Lap | Húzás közben | Kifutás |
|---|---|---|---|---|
| mostani (JavaScript, CanvasKit) | Chrome | Statisztika | 114 (1,8) | 59 (1,8) |
| | Chrome | részletező | 95 (3,9) | 59 (1,0) |
| | Firefox | Statisztika | 93 (2,5) | 117 (0,4) |
| | Firefox | részletező | 88 (2,4) | 85 (6,9) |
| CanvasKit, közvetlen rajzolás | Chrome | Statisztika | 95 (3,2) | 60 (0,6) |
| | Chrome | részletező | 110 (2,4) | 59 (0,6) |
| WebAssembly, külön rajzoló szál | Chrome | Statisztika | 107 (2,8) | 61 (3,4) |
| | Chrome | részletező | 83 (3,3) | 59 (2,0) |
| | Firefox | Statisztika | 25 (24,7) | 25 (25,3) |
| | Firefox | részletező | 23 (23,4) | 23 (23,2) |

A felhasználó szemre is a mostanit találta a legjobbnak, és azt sem jónak.

### Mérés a fejlesztői gépen

A két legrosszabb lap CPU-profilja a D2 és a D3 előtt és után, két-két
futás szélső értékei, 14 400 pontos trackkel. A track sebessége kitalált,
a valódiaké ennél kevésbé vagy jobban is ingadozhat.

| Mutató | Előtte | Utána |
|---|---|---|
| Statisztika, a leghosszabb képkocka | 113–121 ms | 6,1–6,7 ms |
| Részletező, a leghosszabb képkocka | 18,8–20,4 ms | 9,6–9,8 ms |
| Részletező, a kirajzolás képkockánként | 1,8–1,9 ms | 0,9–1,0 ms |

## Döntések

### D1 — Marad a JavaScript és a CanvasKit (javaslat)

A `--wasm` build Chrome-ban nem gyorsabb, Firefoxban a negyedére lassít. A
hozzá kellő `Cross-Origin-Embedder-Policy` fejléc sem kerül be, a CSP és a
Caddyfile nem változik. A CanvasKit közvetlen rajzolása sem jobb egyértelműen.

### D2 — A lapok előre felépülnek (javaslat)

- A `WebScrollColumn` 4000 képpontnyi tartalmat épít fel a látható rész
  körül; kirajzolni továbbra is csak a láthatót rajzolja ki.
- **Ok:** egy szakasz egyetlen listaelem. A polár-táblázat eddig görgetés
  közben, egyetlen képkocka alatt épült fel, onnan jött a 113–121 ms.
- **Ára:** a lap megnyitása egyben építi fel a tartalmat, a részletező
  térképe pedig görgetés nélkül is letölti a csempéit.

### D3 — A track azonos színű szakaszai egy hívásban (javaslat)

- A `TrackMap` szín szerint csoportosítja a szakaszokat. A `flutter_map` az
  egymást követő, azonos stílusú vonalakat egy rajzhívásba vonja össze.
- **Ok:** a web minden képkockán újrarajzolja a látható térképet. Ingadozó
  sebességnél ez több száz hívás volt.
- **Látható különbség:** ahol a track keresztezi önmagát, nem mindig a
  később vitorlázott szakasz van felül. A widget közös, ezért a telefonos
  appban is így lesz.

### D4 — A Chrome 60-as korlátja (nyitott)

- **Ok:** a Chrome a 145-ös verzió óta 120 Hz-es androidos telefonon is
  legfeljebb 60-szor futtatja a lap `requestAnimationFrame`-jét
  (`kThrottleMainFrameTo60Hz`). Csak addig enged többet, amíg az ujj mozog.
  A sima weblapot a böngésző görgeti, ott ez nem látszik; a Flutter maga
  rajzol, ezért a kifutás nála 60.
- **Van kerülőút:** egy worker saját ütemére nem vonatkozik a korlát. Nem
  dokumentált viselkedésre épül, ezért csak külön döntéssel és a telefonon
  mérve kerülhet be.

### D5 — iPhone-on a cél az akadásmentes 60 (felhasználói döntés)

A Safari weblapból nem oldható 120-ra.

## Az élesítés után (2026-12-26)

A felhasználó a telefonján nem vett észre javulást. A D2 és a D3 a
fejlesztői gépen mért akadásokat megszüntette, de szemre a D4 korlátja
maradt a meghatározó, vagy olyasmi, amit még nem mértünk. További mérés és
optimalizálás későbbre kerül (`docs/deferred.md`).

## Következmények

- Új, hosszú lapnál nézni kell, hogy a 4000 képpont elég-e.
- Egy Flutter-frissítés után a D1 újra mérhető; a mostani eredmény a
  3.41.9-re szól.

## Források

- [aumb/flutter_shim](https://github.com/aumb/flutter_shim)
- [AFK-surf/invar #2508](https://github.com/AFK-surf/invar/pull/2508)
- [unoplatform/uno #25181](https://github.com/unoplatform/uno/pull/25181)
