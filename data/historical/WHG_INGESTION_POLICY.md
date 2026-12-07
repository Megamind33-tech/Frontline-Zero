# World Historical Gazetteer ingestion policy

Reviewed: 2026-12-07  
Target scenario: 1750

WHG is a discovery and reconciliation service, not a blanket-licensed world dataset. Each source gazetteer and contributed dataset keeps its own licence. WHG's CC-BY-4.0 curation layer is an additional licence over WHG's own linkage/reconciliation work, not a replacement for underlying record rights.

## Rights gate for shipped records

A place attestation may enter the distributable campaign data only when all of the following are captured:

- Stable WHG/entity identifier and originating source namespace
- Source record identifier and source record URL
- Source name, rights holder and canonical source URL
- SPDX licence identifier and licence URL
- Explicit commercial-use and adaptation permissions
- Attribution text and attribution-required flag
- Share-alike status and a compatibility decision
- Retrieval date and the exact response's attribution payload
- Temporal bounds and supporting evidence for the claimed historical period

The redistributable flag is mandatory but not sufficient by itself. The import pipeline must also inspect the licence permissions. downloadable=false is not equivalent to redistributable=false.

## HTTP response handling

| Response | Meaning | Importer action |
|---|---|---|
| 200 | Record returned | Parse record and its attribution; run rights and temporal gates |
| 404 | Identifier not found | Record a missing identifier; do not invent a record |
| 451 | Source does not permit WHG to redistribute the record | Do not retry, do not copy the payload; use WHG only as a discovery lead and contact/source the rights holder under its terms |
| 503 | Upstream service unavailable | Retry after Retry-After; never cache as a permanent absence |
| 429 | Rate limit | Back off according to response headers and published service limits |

The current Entity API returns 451 for non-redistributable records. Multi-record responses carry a root attribution object keyed by namespace; a single Entity API response carries a flat per-record attribution object. The parser must support these as separate shapes and must never silently substitute one for the other.

## Reconciliation and identity

WHG reconciliation is a candidate suggester, not an identity adjudicator. A high score is not proof that two names refer to the same historical place. Keep candidate matches pending human review, preserve alternate source attestations, and record the reason for any accepted linkage.

A modern gazetteer point is not evidence that a place existed at the 1750 snapshot. Use WHG for discovery, variant names, source references and possible locations; verify the 1750 existence, historical name and political context with independently citable historical evidence.

## WHG curation licence dates

WHG documentation states that its own editorial and curation layer was CC-BY-NC 4.0 through 2026-09-30. Material published from 2026-10-01 is CC-BY-4.0. A copy obtained under the earlier terms remains under those earlier terms. This date change does not change any underlying source dataset's licence.

## Implementation references

- API and attribution shapes: https://docs.whgazetteer.org/content/technical/apis.html
- WHG documentation licence and data scope: https://docs.whgazetteer.org/content/license.html
- Recognised source licences: https://www.whgazetteer.org/licenses/
- Public dataset catalogue: https://whgazetteer.org/public_data/
- Place attestation schema: schema/historical-place-attestation.schema.json
- Machine-readable source register: sources.json

## Current status

No WHG records have been imported into the game dataset yet. The 1750 campaign remains a research scaffold until source-specific records pass the rights, temporal-evidence and historical-review gates.
