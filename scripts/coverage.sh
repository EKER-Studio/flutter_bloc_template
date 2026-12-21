#!/usr/bin/env bash

# ==============================================================================
# Script Name: coverage.sh
# Description: Runs the test suite with coverage and checks filtered line
#              coverage against a threshold. Generated files and localization
#              output are excluded, matching the CI gate.
# Usage: scripts/coverage.sh [--no-run]
#        --no-run  Reuse coverage/lcov.info from a previous test run.
# Environment:
#        COVERAGE_MIN  Minimum filtered line coverage (default: 85).
# ==============================================================================

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

COVERAGE_MIN="${COVERAGE_MIN:-85}"
RUN_TESTS=1

for arg in "$@"; do
    case "$arg" in
        --no-run) RUN_TESTS=0 ;;
        *)
            echo "Unknown argument: $arg" >&2
            echo "Usage: $0 [--no-run]" >&2
            exit 2
            ;;
    esac
done

if ! awk -v minimum="$COVERAGE_MIN" \
    'BEGIN { exit !(minimum ~ /^[0-9]+([.][0-9]+)?$/ && minimum >= 0 && minimum <= 100) }'; then
    echo "COVERAGE_MIN must be a number between 0 and 100." >&2
    exit 2
fi

if [[ "$RUN_TESTS" -eq 1 ]]; then
    echo "Running tests with coverage..."
    flutter test --coverage --exclude-tags "golden,screenshot"
fi

LCOV_FILE="coverage/lcov.info"
if [[ ! -f "$LCOV_FILE" ]]; then
    echo "Missing $LCOV_FILE; cannot verify coverage." >&2
    exit 1
fi

FILTERED_FILE="coverage/lcov.filtered.info"
awk '
    /^SF:/ {
        skip = ($0 ~ /\.g\.dart/ || $0 ~ /app_localizations.*\.dart/)
    }
    !skip { print }
' "$LCOV_FILE" > "$FILTERED_FILE"

TOTAL_LF=$(awk -F: '/^LF:/ { total += $2 } END { print total + 0 }' "$FILTERED_FILE")
TOTAL_LH=$(awk -F: '/^LH:/ { total += $2 } END { print total + 0 }' "$FILTERED_FILE")

if [[ "$TOTAL_LF" -le 0 ]]; then
    echo "Filtered coverage report contains no executable lines." >&2
    exit 1
fi

PCT=$(awk -v lh="$TOTAL_LH" -v lf="$TOTAL_LF" \
    'BEGIN { printf "%.2f", (lh / lf) * 100 }')

echo "Filtered line coverage: ${PCT}% (${TOTAL_LH}/${TOTAL_LF})"

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    {
        echo "### 📊 Test Coverage Summary"
        echo "| Metric | Value |"
        echo "| :--- | :--- |"
        echo "| **Line Coverage** | \`${PCT}%\` |"
        echo "| **Lines Hit / Total** | \`${TOTAL_LH}\` / \`${TOTAL_LF}\` |"
    } >> "$GITHUB_STEP_SUMMARY"
fi

BELOW=$(awk -v pct="$PCT" -v min="$COVERAGE_MIN" \
    'BEGIN { print (pct < min) ? 1 : 0 }')

if [[ "$BELOW" -eq 1 ]]; then
    if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
        echo "| **Status** | ❌ **FAIL** — below \`${COVERAGE_MIN}%\` threshold |" \
            >> "$GITHUB_STEP_SUMMARY"
    fi
    echo -e "${RED}Line coverage ${PCT}% is below the required ${COVERAGE_MIN}% threshold.${NC}" >&2
    exit 1
fi

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    echo "| **Status** | ✅ PASS (≥ \`${COVERAGE_MIN}%\`) |" \
        >> "$GITHUB_STEP_SUMMARY"
fi
echo -e "${GREEN}Coverage meets the ${COVERAGE_MIN}% threshold.${NC}"
