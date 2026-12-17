## Dutch East Indies Census and Administrative Boundaries, 1930

This repository contains a harmonized dataset from the
[1930 Dutch East Indies census](https://en.wikipedia.org/wiki/1930_Dutch_East_Indies_census)
(*Volkstelling 1930*) at its lowest administrative level, linked to a historical
boundary layer. It covers 691 districts and subdivisions across the Netherlands
East Indies, with population by category and sex, land area, density, town
population, population in 1920, and farmland on Java.

The primary source is *Volkstelling 1930; Census of 1930 in Netherlands India*
(Batavia: Landsdrukkerij, 1933–1936). The original tables are available through
[Leiden University Libraries](https://digitalcollections.universiteitleiden.nl/view/item/1085284).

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

See [`documentation/data-notes.md`](documentation/data-notes.md) for sources,
coverage, and known limitations.

## Data construction

The population counts are transcribed from Table 1 in the *Volkstelling 1930*
volumes; the other variables come from the tables on density, growth, and towns.
The Java and Madura component began with the `district_data.csv` file in the
replication materials for Thomas B. Pepinsky, [“Colonial Migration and the
Origins of Governance: Theory and Evidence From Java”](https://doi.org/10.1177/0010414015626442),
*Comparative Political Studies* 49(9) (2016): 1201–1237). The Sumatra and
remaining-island records are project transcriptions of the original census
tables. Names, administrative hierarchy, and map identifiers are harmonized
across these components.

Values are retained as printed, except for two misprints. Two census rows do not
add up in the source itself. Both are described in the
[data notes](documentation/data-notes.md).

The atlas map sheets were georeferenced in QGIS and their historical
administrative boundaries were manually digitized (on-screen traced). The
source maps are in *Grote Atlas van Nederlands Oost-Indië* (2003), pp. 70,
211–212, 343, 372, and 373. The GADM 4.0 Indonesia level-0 shapefile was used
as base geometry (downloaded 30 March 2022). The atlas is available through
the [National Archives of the Netherlands](https://www.nationaalarchief.nl/onderzoeken/archief/2.14.97).

Key measurement notes:

- `adm0`–`adm3` provide a standardized historical hierarchy. Colonial terms
  varied by region, so the original fields are retained alongside it.

  | Field | Meaning | Distinct units |
  |---|---|---:|
  | `adm0` | Broad island or census-region grouping | 3 |
  | `adm1` | Province, residency, or government | 22 |
  | `adm2` | Regency or division | 150 |
  | `adm3` | Lowest-level census unit: district or subdivision | 691 |

- Java and Madura use `province`–`regency`–`district`; Sumatra and the outer
  islands use `residency` or `government`–`division`–`subdivision`.
- The map shows `nativetotal` divided by `area_km2`.
- The population labels reproduce historical colonial census categories; they
  are not contemporary social classifications.

## Getting started

Download the repository and join the files on `AREA_2` and `CODE_2`. The
shapefile consists of its `.shp`, `.dbf`, `.shx`, and `.prj` companion files; keep
them together.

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

Run `scripts/make_native_population_map.R` from the repository root to recreate
the map. It saves two images: a wide one for computer screens and a tall one for
phones. Required packages: `sf`, `dplyr`, `ggplot2`,
`patchwork`, `ragg`, and `systemfonts`.

## License

The tabular compilation, documentation, and code are released under [CC0 1.0](LICENSE).
Scientific citation is appreciated. The historical boundary layer is derived
from GADM base geometry and is excluded from the CC0 dedication. No unmodified
GADM data are included; consult the GADM terms before redistributing the
boundary layer. The base layer is available from GADM's [archived version 4.0
country page](https://gadm.org/download_country40.html). Neighbouring countries
in the map (`data/spatial/neighbours.geojson`) come from Natural Earth and are in
the public domain.

## Version history

### Version 1.1

December 16, 2026. Adds land area, density, towns, the 1920 population, and
farmland, and corrects errors in version 1.0, including unit labels in the
boundary layer. Users of version 1.0 should read the
[list of changes](documentation/changes-1.1.md).

### Version 1.0

Initial public release, July 28, 2026.
