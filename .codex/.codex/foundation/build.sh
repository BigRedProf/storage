#!/usr/bin/env bash
set -euo pipefail

echo "[build] starting build"
echo "[build] pwd: $(pwd)"

# shellcheck source=/dev/null
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

load_project_setenv_if_present "build"

if [ -z "${BRP_SOLUTIONS}" ]; then
	fail "build" "BRP_SOLUTIONS is not set. Define it in .codex/setenv.sh."
fi

# Split BRP_SOLUTIONS into array safely (space-delimited by design)
read -r -a solutions <<< "${BRP_SOLUTIONS}"

log_list "build" "Build targets" "${solutions[@]}"

local_missing=0
for sln in "${solutions[@]}"; do
	if [ ! -f "${sln}" ]; then
		warn "build" "Missing solution: ${sln}"
		local_missing=1
	fi
done
if [ "${local_missing}" -ne 0 ]; then
	fail "build" "One or more solutions were missing"
fi

for sln in "${solutions[@]}"; do
	dotnet_restore "build" "${sln}"
done

for sln in "${solutions[@]}"; do
	dotnet_build_release "build" "${sln}"
done

ok "build" "Complete"
