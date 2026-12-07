# Historical-world source register

Research target: 1700–1815. This register distinguishes reusable datasets from discovery-only sources and restricted comparators.

## Approved base-geometry inputs

### Natural Earth — 1:10m Physical Vectors

- Source: https://www.naturalearthdata.com/downloads/10m-physical-vectors/
- Terms: https://www.naturalearthdata.com/about/terms-of-use/
- Verified release details: current page lists the 1:10m physical vector bundle as version 5.1.1; the land layer is version 5.1.1 and the coastline layer is version 4.1.0.
- Reuse status: public domain, including commercial reuse and modification.
- Intended use: physical land and coastline reference only.
- Explicit exclusion: do not use Natural Earth's contemporary political borders as 18th-century sovereignty or control boundaries.
- Caveat: Natural Earth warns users to review source/manipulation notes and disclaims accuracy guarantees. Preserve release metadata and run geometry validation after download.

The initial import manifest is `physical_layers.json`. No raw GIS archive is copied into this commit.

## Historical place discovery

### World Historical Gazetteer (WHG)

- Platform: https://whgazetteer.org/
- API documentation: https://docs.whgazetteer.org/content/technical/apis.html
- Licence register: https://www.whgazetteer.org/licenses/
- Intended use: discover historical place records, dated toponyms, temporal metadata, source links and possible gazetteer matches.
- Reuse status: conditional. WHG explicitly states that its aggregate contains source datasets with different licences; each record/source namespace must be checked independently. Its own CC-BY-4.0 curation licence is additional to, not a replacement for, the source licence.
- Import rule: retain source namespace, record ID, attribution object, source URL, source licence and access date. Reject records whose source terms do not permit commercial redistribution/adaptation.

## Excluded from shipped data unless rights change

### Euratlas historical political boundaries

- Discovery page: https://library.duke.edu/data/sources/euratlas
- The Duke Libraries page describes the 1700 and 1800 political boundary datasets but states access is limited to current Duke University students, faculty and staff, with licensing restrictions.
- Decision: research/reference lead only; do not redistribute, adapt or ship its geometry in this project without explicit rights clearance.

### World Back Then

- Platform: https://backthen.world/
- Its stated sources include a historical-boundary GIS shapefile dataset and Wikipedia-derived descriptions. Its public page does not establish a clear reusable licence for the underlying boundary geometry.
- Decision: comparative research interface only; no geometry or text import until underlying dataset rights and provenance are independently established.

## Research rules

- Historical borders are date-specific evidence, not timeless lines.
- A polity's claimed territory, effective control, tributary sphere and sovereign authority must be separate attributes.
- A gazetteer point is evidence of a place, not evidence of the polity controlling it.
- A map from 1700 or 1800 is not automatically accurate for intermediate years.
- Where sources conflict, preserve both interpretations and mark the record disputed rather than silently choosing one.
