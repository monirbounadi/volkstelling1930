## Dutch East Indies Census and Administrative Boundaries, 1930

[*Volkstelling 1930*](https://en.wikipedia.org/wiki/1930_Dutch_East_Indies_census)
for 691 districts and subdivisions, with a shapefile of their boundaries.
Population by category and sex, land area, density, and town population for all
units. 1920 population for 599 of them. Farmland for Java and Madura only.

<p align="center">
  <picture>
    <source media="(max-width: 600px)" srcset="assets/native-population-density-1930-phone.png">
    <img src="assets/native-population-density-1930.png" alt="Map of Native population density in the Dutch East Indies in 1930, by lowest-level administrative unit, with Java and Madura enlarged" width="900">
  </picture>
</p>

<p align="center">Boundaries: <em>Grote Atlas van Nederlands Oost-Indië</em>. Population and area: <em>Volkstelling 1930</em>.</p>

## Citation

If you use this data, please cite:

```bibtex
@dataset{bounadi_2026_dutch_east_indies_census,
  title   = {Dutch East Indies Census and Administrative Boundaries, 1930},
  author  = {Bounadi, Monir},
  year    = {2026},
  version = {1.1}
}
```

## Files and variables

| File | Unit of observation | Observations |
|---|---|---:|
| `data/administrative_units.csv` | Lowest-level administrative unit | 691 |
| `data/population_1920.csv` | Unit the census could compare with 1920 | 599 |
| `data/java_farmland.csv` | District of Java and Madura | 431 |
| `data/towns.csv` | Town | 171 |
| `data/town_units.csv` | Town by unit | 178 |
| `data/spatial/map1930.*` | Polygon part | 8,301 |

`AREA_2` and `CODE_2` together identify a unit in every file except `towns.csv`.

**`administrative_units.csv`**

| Variable | Meaning |
|---|---|
| `AREA_2`, `CODE_2` | Unit identifier |
| `NAME_2` | Unit name in the boundary layer |
| `adm0`–`adm3` | Standardized hierarchy, from island group to lowest-level unit |
| `islands`, `province`, `regency`, `district`, `residency`, `government`, `division`, `subdivision` | Hierarchy in the census's own terms; blank where a term was not used |
| `nativemen`, `nativewomen`, `nativetotal` | Native population |
| `eurmen`, `eurwomen`, `eurtotal` | Europeans and persons assimilated to them |
| `chinesemen`, `chinesewomen`, `chinesetotal` | Chinese population |
| `othermen`, `otherwomen`, `othertotal` | Other foreign Asiatics |
| `totalmen`, `totalwomen`, `total` | All inhabitants |
| `area_km2` | Land area, km² |
| `density_per_km2` | Inhabitants per km² |
| `town_total` | Inhabitants living in places the census counts as towns; 0 if none |

**`population_1920.csv`**

| Variable | Meaning |
|---|---|
| `nativemen1920` … `total1920` | Population in 1920, with the same 15 categories as above |

**`java_farmland.csv`**

| Variable | Meaning |
|---|---|
| `sawah_km2` | Irrigated rice fields, km² |
| `farmland_km2` | All Native farmland, including rice fields, km² |

**`towns.csv`** and **`town_units.csv`**

| Variable | Meaning |
|---|---|
| `order`, `town` | Position in the census table, and name |
| `kind` | Municipality, capital, or other town |
| `section` | Region heading in the census table |
| `nativemen` … `total` | Population by category and sex, as above |
| `persons` | Inhabitants of the town who lived in the unit |

## Sources

- **Population:** *Volkstelling 1930; Census of 1930 in Netherlands India* (Batavia:
  Landsdrukkerij, 1933–1936), Table 1, [online in Leiden](https://digitalcollections.universiteitleiden.nl/view/item/1085284).
  Java and Madura started from `district_data.csv` in the replication files for
  Thomas B. Pepinsky, [“Colonial Migration and the Origins of Governance: Theory and
  Evidence From Java”](https://doi.org/10.1177/0010414015626442), *Comparative
  Political Studies* 49(9) (2016): 1201–1237. The other islands were transcribed
  from the census.
- **Area, density, 1920 population, towns, farmland:** other tables in the same volumes.
- **Boundaries:** traced by hand in QGIS from georeferenced sheets of *Grote Atlas van Nederlands Oost-Indië*
  (2003), pp. 70, 211–212, 343, 372, and 373
  ([National Archives of the Netherlands](https://www.nationaalarchief.nl/onderzoeken/archief/2.14.97)),
  on top of GADM 4.0, Indonesia level 0 (downloaded 30 March 2022).

## Known problems

- Two misprints in the census are corrected: Teloekbetoeng and Palembang.
- Hollandia and Zuid-Nieuw-Guinee do not add up in the census, which only had rough
  estimates for parts of both. They are left as printed.
- The census does not print 1920 counts for these units, only 1930 as a percentage of
  1920. The counts are worked out from that. The largest can be off by about ten people.
- The Pakoealaman in Jogjakarta (10,776 people) is missing. It has no polygon.
- Use `area_km2`, not the area of the polygons. For 16 units, mostly small islands
  and towns, the two differ by a factor of more than 1.5.

More in the [data notes](documentation/data-notes.md).

## Levels and categories

Java and Madura: province, regency, district. Other islands: residency or
government, division, subdivision.

| Field | Meaning | Distinct units |
|---|---|---:|
| `adm0` | Broad island or census-region grouping | 3 |
| `adm1` | Province, residency, or government | 22 |
| `adm2` | Regency or division | 150 |
| `adm3` | Lowest-level census unit: district or subdivision | 691 |

Native, European, Chinese, and Other are the categories of the colonial census. The
map is `nativetotal` divided by `area_km2`.

## Getting started

Join on `AREA_2` and `CODE_2`. Keep the `.shp`, `.shx`, `.dbf`, and `.prj` files in
the same folder.

### Code examples

<details>
<summary>Python</summary>

```python
import geopandas as gpd
import pandas as pd

census = pd.read_csv("data/administrative_units.csv")
boundaries = gpd.read_file("data/spatial/map1930.shp")

data = boundaries.merge(
    census,
    on=["AREA_2", "CODE_2"],
    how="left",
    validate="many_to_one",
)
```

</details>

<details>
<summary>R</summary>

```r
library(sf)
library(dplyr)

census <- read.csv("data/administrative_units.csv")
boundaries <- st_read("data/spatial/map1930.shp", quiet = TRUE)

data <- left_join(boundaries, census, by = c("AREA_2", "CODE_2"))
```

</details>

<details>
<summary>Stata</summary>

```stata
import delimited "data/administrative_units.csv", clear varnames(1) case(preserve) encoding("utf-8")
isid AREA_2 CODE_2
tempfile census
save `census'

spshape2dta "data/spatial/map1930.shp", saving(map1930) replace
use map1930.dta, clear
merge m:1 AREA_2 CODE_2 using `census', keep(master match) nogen
```

</details>

To redraw the map, run `scripts/make_native_population_map.R` from the repository
root. It needs `sf`, `dplyr`, `ggplot2`, `patchwork`, `ragg`, and `systemfonts`.

## License

Tables, documentation, and code: [CC0 1.0](LICENSE). Please cite anyway.

Boundary layer: not CC0, since it builds on GADM. Check their terms before you
redistribute it. The original GADM file is not included
([download version 4.0](https://gadm.org/download_country40.html)).

`data/spatial/neighbours.geojson`: Natural Earth, public domain.

## Version history

### Version 1.1

December 16, 2026. New: land area, density, towns, 1920 population, farmland. Wrong
labels in the boundary layer and a few wrong census cells are corrected. If you used
1.0, read the [list of changes](documentation/changes-1.1.md).

### Version 1.0

Initial public release, July 28, 2026.
