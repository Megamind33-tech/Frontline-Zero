#!/usr/bin/env python3
"""Validate the 1750 historical scenario, source registry and source-backed records."""
from __future__ import annotations

import json
import sys
from pathlib import Path

from jsonschema import Draft202012Validator, FormatChecker

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "historical"
SCENARIO_DIR = DATA / "scenarios" / "1750"
SCENARIO = SCENARIO_DIR / "scenario.json"
SOURCES = DATA / "sources.json"
SCHEMAS = DATA / "schema"


def load(path: Path):
    with path.open(encoding="utf-8") as handle:
        return json.load(handle)


def validate_schema(schema_path: Path, value, label: str) -> None:
    schema = load(schema_path)
    Draft202012Validator.check_schema(schema)
    validator = Draft202012Validator(schema, format_checker=FormatChecker())
    errors = sorted(validator.iter_errors(value), key=lambda error: list(map(str, error.path)))
    if errors:
        for error in errors:
            location = ".".join(map(str, error.path)) or "<root>"
            print(f"ERROR {label}:{location}: {error.message}", file=sys.stderr)
        raise SystemExit(1)


def main() -> None:
    scenario = load(SCENARIO)
    sources_doc = load(SOURCES)
    source_ids = [item["id"] for item in sources_doc["sources"]]
    if len(source_ids) != len(set(source_ids)):
        raise SystemExit("ERROR sources.json: duplicate source id")

    validate_schema(SCHEMAS / "historical-scenario.schema.json", scenario, "scenario.json")
    if scenario["scenario_year"] != 1750:
        raise SystemExit("ERROR scenario.json: first campaign year must remain 1750")
    if scenario["research_window"]["start_year"] > 1750 or scenario["research_window"]["end_year"] < 1750:
        raise SystemExit("ERROR scenario.json: research window must contain 1750")

    record_sets = [
        ("polities", SCHEMAS / "polity.schema.json"),
        ("places", SCHEMAS / "historical-place-attestation.schema.json"),
    ]
    seen_ids: set[str] = set()
    for collection, schema_path in record_sets:
        for index, record in enumerate(scenario["campaign_data"][collection]):
            label = f"{collection}[{index}]"
            validate_schema(schema_path, record, label)
            record_id = record["id"]
            if record_id in seen_ids:
                raise SystemExit(f"ERROR {label}: duplicate record id {record_id}")
            seen_ids.add(record_id)
            unknown = set(record["sources"]) - set(source_ids) if collection == "polities" else {record["source_id"]} - set(source_ids)
            if unknown:
                raise SystemExit(f"ERROR {label}: unknown source ids: {sorted(unknown)}")
            if collection == "places":
                if record["redistributable"] is not True:
                    raise SystemExit(f"ERROR {label}: non-redistributable source records cannot enter campaign data")
                permissions = record["license"]
                if permissions["permits_commercial"] is not True or permissions["permits_adaptation"] is not True:
                    raise SystemExit(f"ERROR {label}: shipped place data must permit commercial use and adaptation")

    print(
        "Historical data validation passed: scenario=1750; "
        f"sources={len(source_ids)}; "
        f"polities={len(scenario['campaign_data']['polities'])}; "
        f"place_attestations={len(scenario['campaign_data']['places'])}."
    )
    print("Empty campaign arrays indicate an incomplete research scaffold, not a complete historical world.")


if __name__ == "__main__":
    main()
