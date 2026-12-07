#!/usr/bin/env python3
"""Create a provenance-preserving 1750 subset from Seshat Cliopatria v0.2.2.

This is a candidate geometry extraction only. It does not assert that the
source polygons are definitive or historically uncontested.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import zipfile
from collections import Counter
from pathlib import Path
from typing import Any

SOURCE_VERSION = "v0.2.2"
SOURCE_URL = "https://github.com/Seshat-Global-History-Databank/cliopatria/tree/v0.2.2"
SOURCE_DOI = "https://doi.org/10.5281/zenodo.24518977"
LICENSE = "CC-BY-4.0"
LICENSE_URL = "https://creativecommons.org/licenses/by/4.0/"
YEAR = 1750


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def read_geojson(archive: Path) -> dict[str, Any]:
    with zipfile.ZipFile(archive) as bundle:
        candidates = [name for name in bundle.namelist() if name.lower().endswith(".geojson")]
        if len(candidates) != 1:
            raise ValueError(f"Expected exactly one .geojson file in archive; found {candidates}")
        with bundle.open(candidates[0]) as stream:
            payload = json.load(stream)
    if payload.get("type") != "FeatureCollection" or not isinstance(payload.get("features"), list):
        raise ValueError("Cliopatria input is not a GeoJSON FeatureCollection")
    return payload


def valid_geometry(geometry: Any) -> bool:
    if not isinstance(geometry, dict):
        return False
    kind = geometry.get("type")
    coords = geometry.get("coordinates")
    if kind not in {"Polygon", "MultiPolygon"} or not isinstance(coords, list) or not coords:
        return False

    def valid_ring(ring: Any) -> bool:
        if not isinstance(ring, list) or len(ring) < 4:
            return False
        points = []
        for point in ring:
            if not isinstance(point, list) or len(point) < 2:
                return False
            lon, lat = point[:2]
            if not isinstance(lon, (int, float)) or not isinstance(lat, (int, float)):
                return False
            if not (-180 <= lon <= 180 and -90 <= lat <= 90):
                return False
            points.append((lon, lat))
        return points[0] == points[-1]

    def valid_polygon(polygon: Any) -> bool:
        return isinstance(polygon, list) and len(polygon) > 0 and all(valid_ring(ring) for ring in polygon)

    if kind == "Polygon":
        return valid_polygon(coords)
    return all(valid_polygon(polygon) for polygon in coords)

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True, type=Path, help="Cliopatria v0.2.2 ZIP archive")
    parser.add_argument("--output-dir", required=True, type=Path)
    args = parser.parse_args()

    if not args.input.is_file():
        raise SystemExit(f"Input archive does not exist: {args.input}")

    source_hash = sha256(args.input)
    source = read_geojson(args.input)
    selected: list[dict[str, Any]] = []
    counts: Counter[str] = Counter()
    rejected_geometry = 0
    rejected_interval = 0

    for feature in source["features"]:
        props = feature.get("properties") or {}
        try:
            start, end = int(props["FromYear"]), int(props["ToYear"])
        except (KeyError, TypeError, ValueError):
            rejected_interval += 1
            continue
        if not start <= YEAR <= end:
            continue
        if not valid_geometry(feature.get("geometry")):
            rejected_geometry += 1
            continue
        kind = str(props.get("Type", "UNKNOWN"))
        counts[kind] += 1
        copied = dict(feature)
        copied["properties"] = dict(props)
        copied["properties"]["frontline_zero_provenance"] = {
            "source_id": "seshat_cliopatria_v0_2_2",
            "source_version": SOURCE_VERSION,
            "source_year_interval": [start, end],
            "selected_snapshot_year": YEAR,
            "license": LICENSE,
            "source_doi": SOURCE_DOI
        }
        selected.append(copied)

    if not selected:
        raise SystemExit("No valid features span 1750; refusing to create an empty snapshot.")

    args.output_dir.mkdir(parents=True, exist_ok=True)
    output_geojson = args.output_dir / "cliopatria-1750-candidate.geojson"
    output_manifest = args.output_dir / "cliopatria-1750-manifest.json"
    feature_collection = {
        "type": "FeatureCollection",
        "name": "Cliopatria v0.2.2 — 1750 candidate snapshot",
        "features": selected
    }
    output_geojson.write_text(json.dumps(feature_collection, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    manifest = {
        "scenario_year": YEAR,
        "coordinate_reference_system": "EPSG:4326 longitude-latitude (RFC 7946 GeoJSON coordinate order)",
        "source": SOURCE_URL,
        "source_doi": SOURCE_DOI,
        "source_version": SOURCE_VERSION,
        "source_archive_sha256": source_hash,
        "license": LICENSE,
        "license_url": LICENSE_URL,
        "attribution": "Seshat Cliopatria, Seshat: Global History Databank, version v0.2.2 (2026), https://doi.org/10.5281/zenodo.24518977, licensed under CC BY 4.0. Filtered to the 1750 snapshot for Frontline Zero; changes made.",
        "transformation": "Retained features whose inclusive FromYear–ToYear interval contains 1750; preserved source properties and geometry; added frontline_zero_provenance metadata.",
        "feature_count": len(selected),
        "feature_counts_by_type": dict(sorted(counts.items())),
        "rejected_missing_or_invalid_intervals": rejected_interval,
        "rejected_missing_or_invalid_geometry": rejected_geometry,
        "limitations": [
            "Temporal sampling varies by region; absence of a feature is not proof that a polity did not exist.",
            "Polygons are approximate historical reconstructions and do not encode border uncertainty or disputes.",
            "This is a candidate geometry layer requiring regional historical review before gameplay use."
        ],
        "output_geojson_sha256": sha256(output_geojson)
    }
    output_manifest.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({
        "output": str(output_geojson),
        "manifest": str(output_manifest),
        "feature_count": len(selected),
        "feature_counts_by_type": dict(sorted(counts.items())),
        "archive_sha256": source_hash
    }, indent=2))


if __name__ == "__main__":
    main()
