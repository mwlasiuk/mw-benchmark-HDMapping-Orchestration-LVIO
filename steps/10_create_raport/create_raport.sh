#!/bin/bash
# Step 10: one Markdown report of every result of Steps 3-9, results/RAPORT.md (see README.md, Step 10).
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../algos_lib.sh
source "$SCRIPT_DIR/../../algos_lib.sh"

RESULTS_DIR="$LVIO_ROOT/results"
OUTPUT=""

usage() {
    cat <<EOF
Usage: $0 [--results-dir DIR] [--output FILE]

Collects what Steps 3-9 wrote (run and export summaries, export.json, the Step 5-8 JSON files, the
Step 5 plots, the Step 4 previews and the Step 9 renders) into one Markdown report: every
algorithm, dataset and sequence, with all their values and links to the images and files. Data
only, in algorithms.conf and sequences.conf order. Runs on the host (python3, standard library).

  --results-dir DIR   results of Steps 3-9                     (default: results)
  --output FILE       the report                              (default: <results-dir>/RAPORT.md)

The report always covers every algorithm and sequence (ONLY_ALGOS / ONLY_SEQUENCES are ignored).
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --results-dir) RESULTS_DIR="${2:?--results-dir needs a value}"; shift 2 ;;
        --output)      OUTPUT="${2:?--output needs a value}"; shift 2 ;;
        -h|--help)     usage; exit 0 ;;
        *)             echo "ERROR: unknown argument: $1" >&2; usage >&2; exit 1 ;;
    esac
done

if ! command -v python3 >/dev/null; then
    echo "ERROR: python3 is needed on the host (standard library only)" >&2; exit 1
fi
RESULTS_DIR="$(realpath -m "$RESULTS_DIR")"
if [ ! -d "$RESULTS_DIR" ]; then
    echo "ERROR: no results directory $RESULTS_DIR (run Steps 3-9)" >&2; exit 1
fi
OUTPUT="$(realpath -m "${OUTPUT:-$RESULTS_DIR/RAPORT.md}")"

# Every sequence (id=DATASET=bag) and algorithm (id=dir=distro=DATASETS), in conf order.
SEQS=()
while IFS=$'\t' read -r seq dataset bag; do SEQS+=("$seq=$dataset=$bag"); done < <(ONLY_SEQUENCES='' seq_rows)
ALGOS=()
while IFS=$'\t' read -r distro dir id _input datasets; do
    ALGOS+=("$id=$dir=$distro=$datasets")
done < <(ONLY_ALGOS='' algo_rows)

python3 "$SCRIPT_DIR/create_raport.py" \
    --results "$RESULTS_DIR" --root "$LVIO_ROOT" --output "$OUTPUT" \
    --sequences "${SEQS[@]}" --algos "${ALGOS[@]}"
status=$?
echo "==========================================="
echo "Report: $OUTPUT"
if [ "$status" -ne 0 ]; then
    echo "FAILED: see the [raport] lines above" >&2
    exit "$status"
fi
echo "DONE"
