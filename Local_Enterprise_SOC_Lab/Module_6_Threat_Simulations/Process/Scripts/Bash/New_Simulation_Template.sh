#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  New_Simulation_Template.sh -t <TECHNIQUE> -n <NAME> [options]

Description:
  Creates a standardized simulation directory under <SimulationsRoot>/<Technique>_<Name>,
  copies template files from TemplatesDir, replaces {{TID}}, {{NAME}}, {{DATE}}, and
  {{TIER}} placeholders, and writes UTF-8 output files.

Options:
  -t, --technique <ID>          MITRE ATT&CK technique ID (e.g., T1136.001) [required]
  -n, --name <NAME>             Simulation name (e.g., Create_Local_Account) [required]
  -T, --tier <A|B|C>            Simulation tier (default: A)
  -d, --templates-dir <PATH>    Templates directory (default: $TEMPLATES_DIR or <PATH_TO_TEMPLATES>)
  -r, --simulations-root <PATH> Simulations root directory (default: <PATH_TO_SIMULATIONS_ROOT>)
  -s, --skip-missing-templates  Skip missing non-optional template files instead of failing
  -h, --help                    Show this help message and exit
EOF
}

TECHNIQUE=""
NAME=""
TIER="A"
TEMPLATES_DIR="${TEMPLATES_DIR:-<PATH_TO_TEMPLATES>}"
SIMULATIONS_ROOT="<PATH_TO_SIMULATIONS_ROOT>"
SKIP_MISSING_TEMPLATES=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--technique)
      [[ $# -ge 2 && -n "$2" ]] || { echo "Error: $1 requires a non-empty argument." >&2; exit 1; }
      TECHNIQUE="$2"
      shift 2
      ;;
    -n|--name)
      [[ $# -ge 2 && -n "$2" ]] || { echo "Error: $1 requires a non-empty argument." >&2; exit 1; }
      NAME="$2"
      shift 2
      ;;
    -T|--tier)
      [[ $# -ge 2 ]] || { echo "Error: $1 requires an argument." >&2; exit 1; }
      case "$2" in
        A|B|C) TIER="$2" ;;
        *) echo "Error: --tier must be one of A, B, or C." >&2; exit 1 ;;
      esac
      shift 2
      ;;
    -d|--templates-dir)
      [[ $# -ge 2 && -n "$2" ]] || { echo "Error: $1 requires a non-empty argument." >&2; exit 1; }
      TEMPLATES_DIR="$2"
      shift 2
      ;;
    -r|--simulations-root)
      [[ $# -ge 2 && -n "$2" ]] || { echo "Error: $1 requires a non-empty argument." >&2; exit 1; }
      SIMULATIONS_ROOT="$2"
      shift 2
      ;;
    -s|--skip-missing-templates)
      SKIP_MISSING_TEMPLATES=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$TECHNIQUE" ]]; then
  echo "Error: --technique is required." >&2
  usage >&2
  exit 1
fi

if [[ -z "$NAME" ]]; then
  echo "Error: --name is required." >&2
  usage >&2
  exit 1
fi

if [[ ! -d "$TEMPLATES_DIR" ]]; then
  echo "Error: Templates directory not found: $TEMPLATES_DIR" >&2
  exit 1
fi

SIM_DIR="${SIMULATIONS_ROOT%/}/${TECHNIQUE}_${NAME}"
SIM_DATE="$(date +%F)"

if [[ -e "$SIM_DIR" ]]; then
  echo "Error: Folder already exists: $SIM_DIR" >&2
  exit 1
fi

mkdir -p \
  "${SIM_DIR}/evidence/screenshots" \
  "${SIM_DIR}/evidence/raw_events" \
  "${SIM_DIR}/detections"

install_template_file() {
  local src_path="$1"
  local dst_path="$2"
  local optional="$3"

  if [[ ! -f "$src_path" ]]; then
    if [[ "$optional" == "1" || "$SKIP_MISSING_TEMPLATES" == "1" ]]; then
      return 0
    fi
    echo "Error: Template file not found: $src_path" >&2
    exit 1
  fi

  mkdir -p "$(dirname "$dst_path")"

  python3 - "$src_path" "$dst_path" "$TECHNIQUE" "$NAME" "$SIM_DATE" "$TIER" <<'PYEOF'
import sys

src_path, dst_path, tid, name, date_str, tier = sys.argv[1:7]
with open(src_path, "r", encoding="utf-8") as fh:
    content = fh.read()

updated = (
    content
    .replace("{{TID}}", tid)
    .replace("{{NAME}}", name)
    .replace("{{DATE}}", date_str)
    .replace("{{TIER}}", tier)
)

with open(dst_path, "w", encoding="utf-8", newline="\n") as fh:
    fh.write(updated)
PYEOF
}

TEMPLATE_SPECS=(
  "README.md|README.md|1"
  "00_Test_Plan.md|00_Test_Plan.md|0"
  "01_Preflight_Checklist.md|01_Preflight_Checklist.md|0"
  "02_Execution_Log.md|02_Execution_Log.md|0"
  "03_Detection_Report.md|03_Detection_Report.md|0"
  "04_Change_Record.md|04_Change_Record.md|0"
  "05_Lessons_Learned.md|05_Lessons_Learned.md|0"
  "06_Control_Test_Workpaper.md|06_Control_Test_Workpaper.md|0"
  "07_Incident_Summary.md|07_Incident_Summary.md|0"
  "evidence/Evidence_Index.md|evidence/Evidence_Index.md|1"
  "evidence/queries.md|evidence/queries.md|0"
  "detections/sigma.yml|detections/sigma.yml|0"
  "detections/splunk.spl|detections/splunk.spl|0"
  "detections/suricata.rules|detections/suricata.rules|0"
  "detections/wazuh_rule.xml|detections/wazuh_rule.xml|0"
)

for spec in "${TEMPLATE_SPECS[@]}"; do
  IFS='|' read -r rel_src rel_dst is_opt <<< "$spec"
  install_template_file "${TEMPLATES_DIR}/${rel_src}" "${SIM_DIR}/${rel_dst}" "$is_opt"
done

echo "Created ${SIM_DIR} (Tier ${TIER}) from templates in ${TEMPLATES_DIR}"
echo "Next: complete 00_Test_Plan.md and follow the simulation workflow."
