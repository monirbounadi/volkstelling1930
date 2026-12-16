# Data notes

## Unit of observation

Each row of `data/administrative_units.csv` is a lowest-level administrative
unit (`adm3`) in the 1930 census reconstruction. The file has 691 units:

- 431 in Java and Madura;
- 119 in Sumatra; and
- 141 in Borneo, Celebes, the Lesser Sunda Islands, and the Moluccas.

These are the units for which a census population record was matched to the
historical administrative geography. They are not modern Indonesian
administrative units.

## Geographic hierarchy

`adm0`–`adm3` standardize the historical hierarchy across regions, whose
colonial administrative terms differed. The original source fields (`islands`,
`province`, `residency`, `government`, `regency`, `division`, `district`, and
`subdivision`) are retained for auditability.

| Field | Historical level | Typical source term | Distinct units |
|---|---|---|---:|
| `adm0` | Broad census region | Island or island group | 3 |
| `adm1` | First level | Province, residency, or government | 22 |
| `adm2` | Second level | Regency or division | 150 |
| `adm3` | Lowest level | District or subdivision | 691 |

For example, Java and Madura records commonly follow province–regency–district
hierarchies. In other regions, the equivalent levels may be recorded as
residency or government, division, and subdivision. These are historical
administrative designations, not a uniform modern Indonesian hierarchy.

Bengkoelen, the Lampongsche Districten, and Djambi had no divisions in 1930. For
their 20 units `division` is blank and `adm2` repeats the residency.

| Census region | First level | Second level | Lowest level |
|---|---|---|---|
| Java and Madura | `province` | `regency` | `district` |
| Sumatra | `residency` or `government` | `division` | `subdivision` |
| Borneo, Celebes, Lesser Sunda Islands, and Moluccas | `residency` or `government` | `division` | `subdivision` |

## Population categories

`nativemen`, `nativewomen`, and `nativetotal` reproduce the source census's
historical population category. The labels `European`, `Chinese`, and `Other`
are likewise retained in the field names (`eur*`, `chinese*`, and `other*`) to
make the transcription auditable. They describe colonial administrative
classifications, not present-day identities or analytically neutral groups.

The `total` fields are the corresponding all-category totals. A small number
of source-cell corrections and historical-name normalizations were made in the
original construction workflow.

## Source totals and estimates

`total` preserves the all-category total printed in the census table. For
Hollandia and Zuid-Nieuw-Guinee, the census footnote states that Native totals
include persons in areas for which only a rough estimate was possible. Their
Native and all-category totals therefore need not equal the sums of the reported
male and female counts. Do not impose arithmetic equality on these two rows. All
other rows add up across sex and across population categories.

Version 1.1 corrects three cells:

| Unit | Field | Version 1.0 | Version 1.1 | Reason |
|---|---|---:|---:|---|
| Lamongan | `chinesemen` | 230 | 236 | Transcription error; the census prints 236 |
| Teloekbetoeng | `eurwomen` | 394 | 294 | Misprint; 294 gives the printed unit and residency totals |
| Palembang | `totalmen` | 58,612 | 56,812 | Misprint; 56,812 gives the printed unit and division totals |

The 691 units hold 60,716,457 inhabitants. The printed total for the Netherlands
Indies is 60,727,233. The difference, 10,776, is the Pakoealaman in the town of
Jogjakarta, a separate regency that has no polygon in the boundary layer.

## Land area and density

`area_km2` and `density_per_km2` are transcribed from the census density tables
(Volumes I–V). The areas of the units sum to 1,904,158.62 km² and reproduce every
printed area total for regencies, divisions, residencies, and provinces that has
the same population in print. `density_per_km2` counts all inhabitants, not only
the Native category. The map divides `nativetotal` by `area_km2`.

Use the printed area rather than the area of the polygons. The two agree within
10 percent for 446 units and within 25 percent for 628. They differ by a
factor of more than 1.5 for 16 units, mostly small islands and towns whose outlines were traced from
small-scale maps: Banda, Ternate, Singkawang, Soppeng, Kottagede Solo, Sigli,
Imogiri, Soerakarta, Pelaihari, Madjalengka, Kota Jogjakarta, Weltevreden,
Djailolo, Pare-Pare, Pangkadjene, and Makassar.

## Towns

`data/towns.csv` transcribes the census table of towns: 31 municipalities, two
capitals, and 138 other places that the census counted as towns, with 4,541,519
inhabitants in all. `data/town_units.csv` assigns each town to its unit. Six towns
span more than one unit: Batavia, Jogjakarta, Soerakarta, Kediri, Soerabaja, and
Bindjai. `town_total` sums the town inhabitants of each unit and is 0 where the
census lists no town.

- The Pakoealaman part of Jogjakarta (10,776 persons) belongs to none of the 691
  units and is left out of `town_total`.
- The town of Bandoeng has slightly more Europeans (19,650) than the unit that
  contains it (19,263), so a small part of the town lay in a neighbouring unit. The
  census does not say how many lived there; the whole town is assigned to the unit
  Bandoeng.

## Population in 1920

The 1930 census does not print 1920 counts for its lowest-level units. It prints
the 1930 population as a percentage of the 1920 population, to two decimals, for
each category and sex. `data/population_1920.csv` recovers the counts: the whole
numbers of men and women that reproduce the three printed percentages (men, women,
and total). Counts of some thousands are usually exact; the largest counts may be
off by up to about ten persons.

- **Coverage.** 599 of 691 units. The census left the others out because their
  boundaries had changed since 1920, or printed only a figure for a larger area.
- **Check.** Seventy-seven regencies on Java have figures for all their
  districts. In 75 of them the district counts sum to within 10 persons of the
  printed 1920 regency total. Garoet is 20 persons off. Batavia is 6,699 above the
  printed regency total, although the percentages printed for the regency itself
  imply the district sum.
- **Blank cells.** If nobody of a category lived in the unit in 1930, the census
  prints a dash, and the 1920 count cannot be recovered. It is left blank. It is 0
  where the category was present in 1930 and the census prints a dash.
- **Totals.** `total1920` is the sum of the four categories. In seven units the
  printed total percentage implies a slightly larger 1920 population, and
  `total1920` follows the print: Oost-Seran (205 more), West-Seran (130), Amahai
  (88), Aroe-eilanden (44), Kai-eilanden (32), Wahai (18), and Boven Matan (15).
- **Misprints.** The printed total percentages for Soekodadi, Patjiran, and seven
  districts of Garoet do not match their own categories. The sum of the categories
  is used, and it agrees with the printed regency rows to within 20 persons.

## Farmland on Java and Madura

`data/java_farmland.csv` gives irrigated rice fields (`sawah_km2`) and all Native
farmland (`farmland_km2`) for the 431 districts of Java and Madura. The census has
no such figures for the other islands. The districts of Batavia and Bekasi are
blank because the source gives a footnote instead of a figure.

## Spatial data and matching

The WGS 84 shapefile in `data/spatial/` is the project-created historical
administrative boundary layer. `AREA_2` and `CODE_2` together form the stable
join identifier; `NAME_2` is retained as an auditable historical label. The
name field has a small number of historical spelling/encoding variants, so the
supplied R script intentionally joins on the two identifiers rather than
on the label.

The source spatial layer contains multipart geometry and administrative
enclaves. Its DBF represents historical spellings and character encodings;
use the complete shapefile set (`.shp`, `.shx`, `.dbf`, and `.prj`) together.
Do not treat a modern name match as an equivalent historical boundary match.

Version 1.1 corrects the labels of 483 polygon parts. The geometry is unchanged.

| Part | Label in 1.0 | Label in 1.1 | Evidence |
|---|---|---|---|
| Inland Koetai | Oost-Koetai | West-Koetai | 44,195 km²; printed area 51,520 |
| Coastal Koetai | West-Koetai | Oost-Koetai | 19,272 km²; printed area 17,760 |
| Main island of Poelau Laoet | Marabahan | Poelaulaoet | Unit becomes 2,340 km²; printed area 2,320 |
| Peleng and the Banggai islands | Loewoek | Banggai | Unit becomes 3,049 km²; printed area 3,164 |
| Togian islands | Loewoek | Poso | Census Volume V places Oena-Oena under Poso |
| District next to Buitenzorg | Tjiawi (in TASIKMALAJA) | Tjiawi (in BUITENZORG) | 357 km²; printed area 365 |
| District next to Tasikmalaja | Tjiawi (in BUITENZORG) | Tjiawi (in TASIKMALAJA) | 277 km²; printed area 281 |

Each part is listed in `corrections-boundaries-1.1.csv`. After these corrections
every unit borders another unit of its own regency or division, apart from islands
and three units that are alone in theirs (Billiton, Adikarto, and Sibolga en
Ommelanden).

## Boundary source

The atlas map sheets were georeferenced in QGIS, then their historical
administrative boundaries were manually digitized (on-screen traced). The
source maps are in *Grote Atlas van Nederlands Oost-Indië* (2003), pages 70,
211–212, 343, 372, and 373. The GADM 4.0 Indonesia level-0 shapefile,
downloaded on 30 March 2022, was used as base geometry. The source-image copies
in the project carry National Archives of the Netherlands identifiers beginning
`NL-HaNA_GANOI`.

The resulting spatial files remain subject to the GADM licence and are not
covered by the repository's CC0 dedication.

No unmodified GADM base file is included. Its official archived download page
is linked in `data/spatial/GADM_BASE.md`.
