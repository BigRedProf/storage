#!/usr/bin/env bash
set -euo pipefail

echo "[maintenance] starting maintenance"

# shellcheck source=/dev/null
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_prereqs "maintenance"
load_project_setenv_if_present "maintenance"

SDK_VERSION="$(read_global_json_sdk_version)"
info "maintenance" "global.json SDK version: ${SDK_VERSION}"

ensure_dotnet_sdk "maintenance" "${SDK_VERSION}"
ensure_dotnet_runtimes_from_env "maintenance"

ensure_nuget_cache
ensure_bigredprof_github_nuget_source "maintenance"
restore_dotnet_tools_if_present "maintenance"

ok "maintenance" "Environment ready (no restore/build/test performed)"
