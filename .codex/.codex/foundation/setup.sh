#!/usr/bin/env bash
set -euo pipefail

echo "[setup] starting setup"
echo "[setup] setup.sh path: $(realpath "$0")"
echo "[setup] pwd: $(pwd)"

# shellcheck source=/dev/null
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_prereqs "setup"
load_project_setenv_if_present "setup"

SDK_VERSION="$(read_global_json_sdk_version)"
info "setup" "global.json SDK version: ${SDK_VERSION}"

ensure_dotnet_sdk "setup" "${SDK_VERSION}"
ensure_dotnet_runtimes_from_env "setup"

step "setup" "dotnet --info"
dotnet --info

ensure_nuget_cache
ensure_bigredprof_github_nuget_source "setup"
restore_dotnet_tools_if_present "setup"

ok "setup" "Environment ready (no restore/build/test performed)"
