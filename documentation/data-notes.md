# Data notes

## Unit of observation

Each row of `data/administrative_units.csv` is one unit at the lowest level of the
1930 census (`adm3`). There are 691 of them:

- 431 in Java and Madura;
- 119 in Sumatra; and
- 141 in Borneo, Celebes, the Lesser Sunda Islands, and the Moluccas.

These are the census units that could be matched to the historical map. They are not
modern Indonesian districts.

## Geographic hierarchy

The names of the levels differed between regions. `adm1`, `adm2`, and `adm3` put them
on one scale, and `adm0` is the broad census region. The census's own terms are kept
in separate columns:

| `adm0` | `adm1` | `adm2` | `adm3` |
|---|---|---|---|
| Java and Madura | `province` | `regency` | `district` |
| Sumatra | `residency` or `government` | `division` | `subdivision` |
| Borneo, Celebes, Lesser Sunda Islands, and Moluccas | `residency` or `government` | `division` | `subdivision` |

Bengkoelen, the Lampongsche Districten, and Djambi had no divisions in 1930. For
their 20 units `division` is blank and `adm2` repeats the residency.

In 51 units the name in `adm3` is not spelled exactly as in the census column. In 22
of them the region is added, since names such as Tandjoeng occur twice. The others
write out an abbreviation (Babar-eil becomes Babar-eilanden) or differ by a letter or
two.

## Population categories

The census divides the population into Natives (`native*`), Europeans and
persons assimilated to them (`eur*`), Chinese (`chinese*`), and other foreign
Asiatics (`other*`). These are the categories
of the colonial administration, not present-day identities. The names are kept so
that the numbers can be compared with the printed tables.

`totalmen`, `totalwomen`, and `total` cover all four. A few cells were corrected and
some place names respelled when the file was first put together.

## Source totals and estimates

`total` is the total printed in the census. For Hollandia and Zuid-Nieuw-Guinee, a
footnote in the census says that the Native totals include people in areas where only
a rough estimate was possible. Men and women therefore do not sum to the total in
these two rows. Leave them as they are. All other rows add up, both across
sex and across categories.

Two cells are misprints in the source and are corrected here:

| Unit | Field | Printed | Corrected | Reason |
|---|---|---:|---:|---|
| Teloekbetoeng | `eurwomen` | 394 | 294 | Gives the printed unit and residency totals |
| Palembang | `totalmen` | 58,612 | 56,812 | Gives the printed unit and division totals |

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

The shapefile in `data/spatial/` is in WGS 84. Join it on `AREA_2` and `CODE_2`
together, as the R script does, and not on `NAME_2`. Some names have old spellings or
different character encodings.

A unit can consist of several polygons, and some units are enclaves. A modern district
with the same name does not necessarily have the same boundaries.

Every unit borders another unit of its own regency or division, apart from islands
and three units that are alone in theirs (Billiton, Adikarto, and Sibolga en
Ommelanden).

## Boundary source

The map sheets were georeferenced in QGIS and the boundaries traced by hand on screen.
They come from *Grote Atlas van Nederlands Oost-Indië* (2003), pages 70, 211–212, 343,
372, and 373. The scans have National Archives of the Netherlands identifiers that
begin with `NL-HaNA_GANOI`. The base is the GADM 4.0 shapefile of Indonesia at level 0,
downloaded on 30 March 2022.

Because of that base, the GADM licence applies to the boundary files, and the CC0
dedication does not. The original GADM file is not included. See
`data/spatial/GADM_BASE.md` for the download page.
