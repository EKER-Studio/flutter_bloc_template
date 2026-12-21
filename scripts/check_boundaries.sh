#!/usr/bin/env bash

# ==============================================================================
# Script Name: check_boundaries.sh
# Description: Enforces the architecture layer boundaries documented in
#              agents_project.md.
# Guidance: Runs as part of scripts/before_push.sh and CI.
# ==============================================================================

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

VIOLATIONS=0

report_violation() {
    echo -e "${RED}[BOUNDARY]${NC} $1"
    VIOLATIONS=$((VIOLATIONS + 1))
}

# Domain must stay pure Dart: no Flutter, BLoC, Isar, platform I/O, or
# imports from outer layers.
while IFS= read -r file; do
    case "$file" in
        *.g.dart|*.config.dart) continue ;;
    esac

    while IFS= read -r match; do
        report_violation "domain import outside the domain layer: $file:$match"
    done < <(grep -nE "^import '(dart:(io|ui)|package:(flutter|material_ui|cupertino_ui|flutter_bloc|hydrated_bloc|bloc_concurrency|isar(_community)?)/)" "$file" || true)

    while IFS= read -r match; do
        report_violation "domain imports an outer layer: $file:$match"
    done < <(grep -nE "^import '.*/(data|presentation|infrastructure)/" "$file" || true)
done < <(find lib -path '*/domain/*' -name '*.dart' -type f)

# Presentation may not import persistence models or Isar directly.
while IFS= read -r file; do
    case "$file" in
        *.g.dart|*.config.dart) continue ;;
    esac

    while IFS= read -r match; do
        report_violation "presentation imports data models or Isar: $file:$match"
    done < <(grep -nE "^import '(.*/data/models/|package:isar(_community)?/)" "$file" || true)
done < <(find lib -path '*/presentation/*' -name '*.dart' -type f)

# Data may not depend on presentation.
while IFS= read -r file; do
    case "$file" in
        *.g.dart|*.config.dart) continue ;;
    esac

    while IFS= read -r match; do
        report_violation "data imports presentation: $file:$match"
    done < <(grep -nE "^import '.*/presentation/" "$file" || true)
done < <(find lib -path '*/data/*' -name '*.dart' -type f)

# Presentation may not import concrete data services. Repository/service
# providers under data/providers are the documented composition root that
# presentation is allowed to watch.
while IFS= read -r file; do
    case "$file" in
        *.g.dart|*.config.dart) continue ;;
    esac

    while IFS= read -r match; do
        report_violation "presentation imports a data service: $file:$match"
    done < <(grep -nE "^import '.*/data/services/" "$file" || true)
done < <(find lib -path '*/presentation/*' -name '*.dart' -type f)

# Core may not depend on feature code. Only the composition roots that wire
# features into the app are exempt.
CORE_FEATURE_ALLOWLIST=(
    "lib/core/database/database_module.dart"
    "lib/core/router/app_router.dart"
)

while IFS= read -r file; do
    case "$file" in
        *.g.dart|*.config.dart) continue ;;
    esac

    allowlisted=false
    for entry in "${CORE_FEATURE_ALLOWLIST[@]}"; do
        if [ "$file" = "$entry" ]; then
            allowlisted=true
            break
        fi
    done
    if [ "$allowlisted" = true ]; then
        continue
    fi

    while IFS= read -r match; do
        report_violation "core imports a feature: $file:$match"
    done < <(grep -nE "^import '.*features/" "$file" || true)
done < <(find lib/core -name '*.dart' -type f)

# Normalizes a path containing "." and ".." segments without requiring
# realpath, whose flags differ between macOS and Linux.
normalize_path() {
    local path="$1"
    local -a parts out
    IFS='/' read -r -a parts <<< "$path"
    out=()
    for part in "${parts[@]}"; do
        case "$part" in
            ''|.) ;;
            ..)
                if [ "${#out[@]}" -gt 0 ]; then
                    unset 'out[${#out[@]}-1]'
                fi
                ;;
            *) out+=("$part") ;;
        esac
    done
    local IFS='/'
    printf '%s\n' "${out[*]}"
}

# Presentation may not import another feature's presentation layer.
while IFS= read -r file; do
    case "$file" in
        *.g.dart|*.config.dart) continue ;;
    esac

    current_feature="${file#lib/features/}"
    current_feature="${current_feature%%/*}"

    while IFS= read -r match; do
        import_path="${match#*:import \'}"
        import_path="${import_path%%\'*}"

        case "$import_path" in
            package:flutter_bloc_boilerplate/*)
                resolved="lib/${import_path#package:flutter_bloc_boilerplate/}"
                ;;
            .*)
                resolved="$(normalize_path "$(dirname "$file")/$import_path")"
                ;;
            *)
                continue
                ;;
        esac

        if [[ "$resolved" =~ ^lib/features/([^/]+)/presentation/ ]]; then
            target_feature="${BASH_REMATCH[1]}"
            if [ "$target_feature" != "$current_feature" ]; then
                report_violation "feature imports another feature's presentation layer: $file:$match"
            fi
        fi
    done < <(grep -nE "^import '(\\.|package:flutter_bloc_boilerplate/)" "$file" || true)
done < <(find lib/features -path '*/presentation/*' -name '*.dart' -type f)

# Raw colors belong in the semantic theme tokens, not in UI code.
# The pattern requires a non-word character (or start of line) before "Colors"
# so legitimate AppColors.* token references are not flagged.
while IFS= read -r file; do
    case "$file" in
        *.g.dart|*.config.dart) continue ;;
    esac

    while IFS= read -r match; do
        report_violation "raw color outside the theme token layer: $file:$match"
    done < <(grep -nE 'Color\(0x|(^|[^[:alnum:]_])Colors\.[A-Za-z]+' "$file" | grep -v 'Colors\.transparent' || true)
done < <(find lib -path '*/presentation/*' -name '*.dart' -type f ! -path 'lib/core/presentation/theme/*')

if [ "$VIOLATIONS" -gt 0 ]; then
    echo -e "\n${RED}Architecture boundary check failed with $VIOLATIONS violation(s).${NC}"
    exit 1
fi

echo -e "${GREEN}Architecture boundaries are clean.${NC}"
