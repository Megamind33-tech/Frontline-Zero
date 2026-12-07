# Third-party historical data and attribution register

This file records the data sources currently approved or conditionally approved for the historical-world work. It is not a declaration that all listed source records have been imported.

## Natural Earth physical vectors

- Scope: physical land and coastline reference only.
- Licence: public domain.
- Commercial reuse and modification: permitted.
- Source: https://www.naturalearthdata.com/downloads/10m-physical-vectors/
- Terms: https://www.naturalearthdata.com/about/terms-of-use/
- Release pins: land 5.1.1; coastline 4.1.0.
- Exclusion: contemporary political boundary layers are not used as 1750 borders.

## Seshat Cliopatria v0.2.2

- Scope: candidate historical polity geometry and dated political entities.
- Licence: Creative Commons Attribution 4.0 International (CC BY 4.0).
- Source: https://github.com/Seshat-Global-History-Databank/cliopatria/tree/v0.2.2
- Version DOI: https://doi.org/10.5281/zenodo.24518977
- Research paper: https://doi.org/10.1038/s41597-025-04516-9
- Required attribution: “Seshat Cliopatria, Seshat: Global History Databank, version v0.2.2 (2026), https://doi.org/10.5281/zenodo.24518977, licensed under CC BY 4.0.”
- Required change notice: identify the 1750 temporal filter and any later geometry or property edits.
- Important: this dataset is not yet imported into game assets. Its polygons are approximate reconstructions; temporal sampling varies, and its initial release does not encode border uncertainty or disputes. Every gameplay use requires regional review.

## World Historical Gazetteer

- Scope: historical place discovery and reconciliation; conditional record reuse.
- WHG's own curation layer: CC BY 4.0 for material published from 2026-10-01. Material distributed under the previous CC BY-NC 4.0 terms through 2026-09-30 retains those terms.
- Underlying data: each source gazetteer and contributed dataset retains its own licence. No blanket WHG data licence exists.
- Reuse: inspect per-record/per-response attribution. Require redistributable=true, commercial-use permission and adaptation permission; preserve attribution and share-alike obligations. HTTP 451 records are not to be copied from WHG.
- API and rights handling: see data/historical/WHG_INGESTION_POLICY.md.
- No WHG record has yet been imported into the campaign data.

## OER Project — 1750 CE Political Map

- Scope: global visual cross-check only.
- Licence: CC BY 4.0.
- Source: https://www.oerproject.com/OER-Materials/OER-Media/Images/WHP-Maps/1750-layer-2
- Attribution: “OER Project, 1750 CE Political Map, CC BY 4.0.”
- Do not treat this educational map as the sole boundary authority.

## Scholarly references

The Met Museum and Cambridge University Press references in data/historical/sources.json are used as factual research references. Their articles, images and PDFs are not copied into the repository or game. Our own factual notes cite those works.

## Distribution rule

When any source dataset is actually imported, include the exact version, retrieval date, source archive SHA-256, attribution, licence URL, transformation description and validation results in the generated data manifest. If a licence's obligations are incompatible with the intended game distribution, exclude that data or obtain permission before shipping.
