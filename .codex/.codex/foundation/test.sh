#!/usr/bin/env bash
set -euo pipefail

echo "[test] starting test"
echo "[test] pwd: $(pwd)"

# shellcheck source=/dev/null
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

load_project_setenv_if_present "test"

if [ -z "${BRP_TEST_TARGETS}" ]; then
	fail "test" "BRP_TEST_TARGETS is not set. Define it in .codex/setenv.sh."
fi

read -r -a targets <<< "${BRP_TEST_TARGETS}"
log_list "test" "Test targets" "${targets[@]}"

for t in "${targets[@]}"; do
	if [ ! -f "${t}" ]; then
		fail "test" "Missing test target: ${t}"
	fi
done

for t in "${targets[@]}"; do
	dotnet_restore "test" "${t}"
done

for t in "${targets[@]}"; do
	dotnet_test_release "test" "${t}"
done

ok "test" "Complete"
