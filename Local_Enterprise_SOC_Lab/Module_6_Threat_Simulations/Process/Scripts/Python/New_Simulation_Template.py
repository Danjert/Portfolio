#!/usr/bin/env python3
"""Prepare a simulation folder and starter files from template files.

Creates a standardized simulation directory under
<SimulationsRoot>/<Technique>_<Name>, copies template files from templates_dir,
replaces {{TID}}, {{NAME}}, {{DATE}}, and {{TIER}} placeholders, and writes
UTF-8 output files.

Example:
    python3 New_Simulation_Template.py \
        --technique T1136.001 \
        --name Create_Local_Account \
        --templates-dir "<PATH_TO_TEMPLATES>" \
        --simulations-root "<PATH_TO_SIMULATIONS_ROOT>"
"""

from __future__ import annotations

import argparse
import os
import sys
from datetime import datetime
from pathlib import Path

VALID_TIERS = ("A", "B", "C")

TEMPLATE_MAP: list[tuple[tuple[str, ...], tuple[str, ...], bool]] = [
    (("README.md",), ("README.md",), True),
    (("00_Test_Plan.md",), ("00_Test_Plan.md",), False),
    (("01_Preflight_Checklist.md",), ("01_Preflight_Checklist.md",), False),
    (("02_Execution_Log.md",), ("02_Execution_Log.md",), False),
    (("03_Detection_Report.md",), ("03_Detection_Report.md",), False),
    (("04_Change_Record.md",), ("04_Change_Record.md",), False),
    (("05_Lessons_Learned.md",), ("05_Lessons_Learned.md",), False),
    (("06_Control_Test_Workpaper.md",), ("06_Control_Test_Workpaper.md",), False),
    (("07_Incident_Summary.md",), ("07_Incident_Summary.md",), False),
    (("evidence", "Evidence_Index.md"), ("evidence", "Evidence_Index.md"), True),
    (("evidence", "queries.md"), ("evidence", "queries.md"), False),
    (("detections", "sigma.yml"), ("detections", "sigma.yml"), False),
    (("detections", "splunk.spl"), ("detections", "splunk.spl"), False),
    (("detections", "suricata.rules"), ("detections", "suricata.rules"), False),
    (("detections", "wazuh_rule.xml"), ("detections", "wazuh_rule.xml"), False),
]


def install_template_file(
    src_path: Path,
    dst_path: Path,
    *,
    optional: bool,
    skip_missing_templates: bool,
    technique: str,
    name: str,
    sim_date: str,
    tier: str,
) -> None:
    if not src_path.is_file():
        if optional or skip_missing_templates:
            return
        raise FileNotFoundError(f"Template file not found: {src_path}")

    dst_path.parent.mkdir(parents=True, exist_ok=True)
    raw_content = src_path.read_text(encoding="utf-8")
    updated = (
        raw_content.replace("{{TID}}", technique)
        .replace("{{NAME}}", name)
        .replace("{{DATE}}", sim_date)
        .replace("{{TIER}}", tier)
    )
    dst_path.write_text(updated, encoding="utf-8", newline="\n")


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    default_templates_dir = os.environ.get("TEMPLATES_DIR") or "<PATH_TO_TEMPLATES>"
    parser = argparse.ArgumentParser(
        description="Prepares a simulation folder and starter files from template files."
    )
    parser.add_argument(
        "--technique",
        required=True,
        help="MITRE ATT&CK technique ID (e.g., T1136.001).",
    )
    parser.add_argument(
        "--name",
        required=True,
        help="Simulation name (e.g., Create_Local_Account).",
    )
    parser.add_argument(
        "--tier",
        choices=VALID_TIERS,
        default="A",
        help="Simulation tier (A, B, or C; default: A).",
    )
    parser.add_argument(
        "--templates-dir",
        default=default_templates_dir,
        help="Templates directory path (default: $TEMPLATES_DIR or <PATH_TO_TEMPLATES>).",
    )
    parser.add_argument(
        "--simulations-root",
        default="<PATH_TO_SIMULATIONS_ROOT>",
        help="Simulations root directory path (default: <PATH_TO_SIMULATIONS_ROOT>).",
    )
    parser.add_argument(
        "--skip-missing-templates",
        action="store_true",
        help="Skip missing non-optional template files instead of raising an error.",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)

    technique = args.technique.strip()
    name = args.name.strip()
    templates_dir = Path(args.templates_dir)
    simulations_root = Path(args.simulations_root)

    if not technique:
        print("Error: --technique cannot be empty.", file=sys.stderr)
        return 1
    if not name:
        print("Error: --name cannot be empty.", file=sys.stderr)
        return 1
    if not templates_dir.is_dir():
        print(f"Error: Templates directory not found: {templates_dir}", file=sys.stderr)
        return 1

    sim_dir = simulations_root / f"{technique}_{name}"
    sim_date = datetime.now().strftime("%Y-%m-%d")

    if sim_dir.exists():
        print(f"Error: Folder already exists: {sim_dir}", file=sys.stderr)
        return 1

    (sim_dir / "evidence" / "screenshots").mkdir(parents=True, exist_ok=True)
    (sim_dir / "evidence" / "raw_events").mkdir(parents=True, exist_ok=True)
    (sim_dir / "detections").mkdir(parents=True, exist_ok=True)

    for src_parts, dst_parts, is_optional in TEMPLATE_MAP:
        src_file = templates_dir.joinpath(*src_parts)
        dst_file = sim_dir.joinpath(*dst_parts)
        try:
            install_template_file(
                src_file,
                dst_file,
                optional=is_optional,
                skip_missing_templates=args.skip_missing_templates,
                technique=technique,
                name=name,
                sim_date=sim_date,
                tier=args.tier,
            )
        except FileNotFoundError as exc:
            print(f"Error: {exc}", file=sys.stderr)
            return 1

    print(f"Created {sim_dir} (Tier {args.tier}) from templates in {templates_dir}")
    print("Next: complete 00_Test_Plan.md and follow the simulation workflow.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
