# Changes from version 1.0 to 1.1

December 16, 2026.

## Added

- Land area, density, and town population for all 691 units.
- The 1920 population for 599 units.
- Irrigated rice fields and Native farmland for the 431 districts of Java and
  Madura.
- The population of 171 towns and their link to the units.

## Corrected unit labels in the boundary layer

Anyone who joined version 1.0 to the boundary layer should update West-Koetai,
Oost-Koetai, Marabahan, Poelaulaoet, Loewoek, Banggai, Poso, and the two
districts named Tjiawi. The labels of 483 polygon parts changed; the geometry did
not. Each part is listed in
[`corrections-boundaries-1.1.csv`](corrections-boundaries-1.1.csv).

| Part | Label in 1.0 | Label in 1.1 | Evidence |
|---|---|---|---|
| Inland Koetai | Oost-Koetai | West-Koetai | 44,195 km²; printed area 51,520 |
| Coastal Koetai | West-Koetai | Oost-Koetai | 19,272 km²; printed area 17,760 |
| Main island of Poelau Laoet | Marabahan | Poelaulaoet | Unit becomes 2,340 km²; printed area 2,320 |
| Peleng and the Banggai islands | Loewoek | Banggai | Unit becomes 3,049 km²; printed area 3,164 |
| Togian islands | Loewoek | Poso | Census Volume V places Oena-Oena under Poso |
| District next to Buitenzorg | Tjiawi (in TASIKMALAJA) | Tjiawi (in BUITENZORG) | 357 km²; printed area 365 |
| District next to Tasikmalaja | Tjiawi (in BUITENZORG) | Tjiawi (in TASIKMALAJA) | 277 km²; printed area 281 |

## Corrected census cells

| Unit | Field | 1.0 | 1.1 | Reason |
|---|---|---:|---:|---|
| Lamongan | `chinesemen` | 230 | 236 | Transcription error; the census prints 236 |
| Teloekbetoeng | `eurwomen` | 394 | 294 | Misprint in the source |
| Palembang | `totalmen` | 58,612 | 56,812 | Misprint in the source |

Bengkoelen, the Lampongsche Districten, and Djambi had no divisions, but their 20
units carried division labels from other residencies. `division` is now blank for
them and `adm2` repeats the residency. All changed cells are listed in
[`corrections-census-1.1.csv`](corrections-census-1.1.csv).

## Corrected names

Added December 24, 2026. These five names are now spelled as in the census. `AREA_2`
and `CODE_2` are the same as before, so joins on them are not affected.

| 1.0 | 1.1 | Where |
|---|---|---|
| Bengel | Rengel | `district` |
| Mkale-Rantepao | Makale-Rantepao | `subdivision` |
| Labochanbatoe | Laboehanbatoe | `subdivision` |
| Serbendjadi | Serbeudjadi | `NAME_2` and `adm3`, all files and the boundary layer |
| Soemadang | Soemedang | `NAME_2` and `adm3`, all files and the boundary layer |

## Other

- The map is redrawn from the printed land areas, with a version for phones.
- The Stata example now keeps the capital letters in `AREA_2` and `CODE_2`.
