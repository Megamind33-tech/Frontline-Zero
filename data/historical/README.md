# Historical world data

This directory is the replacement boundary for the fictional campaign data. It is intentionally separate from `third_party/OpenVic`: upstream code remains pinned and unmodified, while our scenario data is independently researched.

## Scope

Research window: 1700–1815. The exact campaign start date, playable powers and initial theatre must be recovered from the approved game Bible before any start-state claims are committed. No invented countries, placeholder provinces or modern borders presented as historical boundaries.

## Data layers

1. **Physical geography:** coastlines, terrain, hydrography and elevation, with dataset version, coordinate reference system and processing history.
2. **Historical places and regions:** settlements, ports, forts, routes, cultural/geographic regions and historically attested names.
3. **Political authority:** polities, confederacies, kingdoms, empires, city-states, tributary relationships, local authorities and contested sovereignty.
4. **Control and claims:** dated control intervals, de facto occupation, claims, autonomy, suzerainty and uncertainty. Control is not synonymous with sovereignty.
5. **Population and economy:** sourced ranges and estimates, trade flows, production and fiscal capacity. Never turn uncertain estimates into false precision.
6. **Events and transitions:** dated changes with sources, competing interpretations and confidence.

## Required provenance

Every factual record must carry one or more source identifiers, a citation locator (page, map sheet, archival call number, dataset feature ID or stable URL), access date, license/redistribution status, temporal coverage and confidence. A source record must distinguish direct evidence from later scholarly interpretation.

## Initial source register

- Natural Earth, physical vectors: use only for base physical geography and modern reference context; do not treat it as 18th-century political geography. Check the dataset's current terms and retain the release/version metadata before importing.
- Open historical maps and gazetteers: each item requires an individual rights review; "available online" does not imply redistributable.
- Scholarly atlases, archival maps and peer-reviewed historical studies: use as evidence and record bibliographic/page-level citations; do not copy protected map artwork into the game.
- OpenVic's existing campaign data: excluded as campaign content. Its parsers and code may be evaluated under the pinned MIT license, but no Victoria 2 proprietary data, maps, art, audio or localisation are to be imported.

## Ingestion policy

- Keep source snapshots and transformed data reproducible.
- Store raw-source metadata separately from normalized game records.
- Use stable IDs independent of display names.
- Preserve historical endonyms, exonyms and dated name variants.
- Model overlapping and contested authority; do not force every place into one modern-style country.
- Validate dates, geometry, parent-child relationships and source coverage before export to OpenVic formats.
- Every generated province/region boundary must link to a source or an explicitly documented editorial construction.

No historical campaign dataset is asserted by this scaffold. The first data batch should be created only after the Bible locks the start date and theatre and each record has traceable evidence.
