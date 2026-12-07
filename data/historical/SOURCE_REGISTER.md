# Historical-world source register

First campaign snapshot: **1750**. Research window: 1700–1815. Intended coverage is global. This register distinguishes reusable datasets from discovery-only sources and restricted comparators.

## Approved base-geometry inputs

### Natural Earth — 1:10m Physical Vectors

- Source: https://www.naturalearthdata.com/downloads/10m-physical-vectors/
- Terms: https://www.naturalearthdata.com/about/terms-of-use/
- Verified release details: current page lists the 1:10m physical vector bundle as version 5.1.1; the land layer is version 5.1.1 and the coastline layer is version 4.1.0.
- Reuse status: public domain, including commercial reuse and modification.
- Intended use: physical land and coastline reference only.
- Explicit exclusion: do not use Natural Earth's contemporary political borders as 18th-century sovereignty or control boundaries.
- Caveat: Natural Earth warns users to review source/manipulation notes and disclaims accuracy guarantees. Preserve release metadata and run geometry validation after download.

The initial physical import manifest is `physical_layers.json`. Cliopatria v0.2.2 is the approved candidate source for historical political polygons, but its GeoJSON has not yet been imported into the game. No raw GIS archive is copied into this commit.

## Candidate historical political geometry

### Seshat Cliopatria v0.2.2

- Repository: https://github.com/Seshat-Global-History-Databank/cliopatria/tree/v0.2.2
- Version DOI: https://doi.org/10.5281/zenodo.24518977
- Research paper: https://doi.org/10.1038/s41597-025-04516-9
- Licence: CC BY 4.0. Commercial redistribution and adaptation are permitted with attribution and indication of changes.
- Dataset structure: GeoJSON features with `Name`, `FromYear`, `ToYear`, `Area`, `Type`, `Wikipedia`, `SeshatID`, `MemberOf` and geometry.
- Intended use: candidate global polity list and historical polygon baseline for the 1750 scenario.
- Import rule: include only rows whose recorded interval contains 1750 (`FromYear <= 1750 <= ToYear`); never interpolate a missing interval. Preserve the original fields and add provenance/validation metadata.
- Limitations: sampling intervals vary by region; polygons are approximate reconstructions from historical map images; border uncertainty and disputes are not encoded; scale/duration choices omit some smaller or shorter-lived polities. The research paper documents these constraints.
- Decision: approved as a candidate starting layer, not as definitive historical truth. Every polity and geometry must be checked against regional scholarship, and uncertainty/authority relationships must be represented separately in Frontline Zero.

## Historical place discovery

### World Historical Gazetteer (WHG)

- Platform: https://whgazetteer.org/
- API documentation: https://docs.whgazetteer.org/content/technical/apis.html
- Licence register: https://www.whgazetteer.org/licenses/
- Intended use: discover historical place records, dated toponyms, temporal metadata, source links and possible gazetteer matches.
- Reuse status: conditional. WHG explicitly states that its aggregate contains source datasets with different licences; each record/source namespace must be checked independently. Its own CC-BY-4.0 curation licence is additional to, not a replacement for, the source licence.
- Date-sensitive licence note: WHG states its curation/aggregation layer and editorial content were CC-BY-NC 4.0 until 30 September 2026; material already distributed under those terms keeps them. Material published from 1 October 2026 is CC-BY 4.0. This change does not relicense the underlying contributed or source datasets.
- API rule: the Entity API's `attribution` block carries source metadata including `license__spdx_id`, `license__url`, `license__permits_commercial`, `license__share_alike`, `license__attribution_required`, and `redistributable`. Multi-record endpoints use a different nested attribution shape. Do not assume the two shapes are interchangeable.
- Legal response rule: HTTP 451 means WHG cannot redistribute that source's record; do not retry with credentials or copy its data. HTTP 503 is transient and must be retried after the stated delay; do not treat it as a missing place. A 404 is a genuine not-found response for that identifier. A downloadable=false flag does not necessarily mean non-redistributable; use the explicit redistributable and licence fields.
- Import rule: retain source namespace, record ID, attribution object, source URL, source licence, retrieval date and temporal evidence. Require commercial and adaptation permissions for shipped data. Review share-alike and attribution obligations for compatibility with the intended distribution. Reject records whose terms do not permit commercial redistribution/adaptation. WHG reconciliation matches are candidates for human review, not adjudicated historical identities.
- API documentation: https://docs.whgazetteer.org/content/technical/apis.html
- Licence documentation: https://docs.whgazetteer.org/content/license.html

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
- WHG place records may be useful for name variants and spatial discovery, but a record is not automatically evidence that a settlement existed in 1750; temporal bounds and independent historical sources must support that assertion.
- Preserve source attestations separately when they disagree; do not let reconciliation score alone determine identity.
- A map from 1700 or 1800 is not automatically accurate for intermediate years.
- Where sources conflict, preserve both interpretations and mark the record disputed rather than silently choosing one.
