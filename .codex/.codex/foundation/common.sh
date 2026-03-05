#!/usr/bin/env bash
set -euo pipefail

# Common utilities for BigRedProf Codex scripts.
# Intended to be sourced by setup.sh, maintenance.sh, build.sh, test.sh.

echo "[common] Loaded common.sh from: $(realpath "${BASH_SOURCE[0]}")"

# ----------------------------
# Pretty output (color + headers)
# ----------------------------

_use_color=0
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
	_use_color=1
fi

_color() {
	local code="$1"
	local text="$2"
	if [ "${_use_color}" -eq 1 ]; then
		printf "\033[%sm%s\033[0m" "${code}" "${text}"
	else
		printf "%s" "${text}"
	fi
}

bold()   { _color "1" "$1"; }
dim()    { _color "2" "$1"; }
red()    { _color "31" "$1"; }
green()  { _color "32" "$1"; }
yellow() { _color "33" "$1"; }
blue()   { _color "34" "$1"; }
magenta(){ _color "35" "$1"; }
cyan()   { _color "36" "$1"; }

print_header() {
	local message="$1"
	local width=78
	local border
	border=$(printf '%*s' "$width" '' | tr ' ' '=')

	echo
	cyan "${border}"; echo
	cyan "* * * "; bold "${message}"; cyan " * * *"; echo
	cyan "${border}"; echo
	echo
}

step() {
	local prefix="$1"
	local message="$2"
	print_header "$(blue "[${prefix}]") $(bold "${message}")"
}

info() {
	local prefix="$1"
	local message="$2"
	echo "$(blue "[${prefix}]") ${message}"
}

ok() {
	local prefix="$1"
	local message="$2"
	echo "$(green "[${prefix}] ✅") ${message}"
}

warn() {
	local prefix="$1"
	local message="$2"
	echo "$(yellow "[${prefix}] ⚠️") ${message}"
}

fail() {
	local prefix="$1"
	local message="$2"
	echo "$(red "[${prefix}] ❌ ERROR:") ${message}"
	exit 1
}

# ----------------------------
# Defaults (may be overridden by .codex/setenv.sh)
# ----------------------------

# Example values:
#   BRP_DOTNET_ROOT="/root/.dotnet"
#   BRP_DOTNET_RUNTIMES="7.0 8.0"
#   BRP_SOLUTIONS="./MyRepo.sln ./src/Other.sln"
#   BRP_TEST_TARGETS="./MyRepo.sln"
#   BRP_BUILD_CONFIGURATION="Release"
: "${BRP_DOTNET_ROOT:=${HOME}/.dotnet}"
: "${BRP_DOTNET_RUNTIMES:=}"
: "${BRP_BUILD_CONFIGURATION:=Release}"
: "${BRP_SOLUTIONS:=}"
: "${BRP_TEST_TARGETS:=}"

# ----------------------------
# Helpers
# ----------------------------

command_exists() {
	command -v "$1" >/dev/null 2>&1
}

require_prereqs() {
	local prefix="$1"
	step "${prefix}" "Checking prerequisites 🔧"

	if ! command_exists curl; then
		fail "${prefix}" "curl not found"
	fi

	if ! command_exists python3; then
		fail "${prefix}" "python3 not found (used to parse global.json)"
	fi

	ok "${prefix}" "Prereqs look good (curl + python3)"
}

read_global_json_sdk_version() {
	python3 - <<'PY'
import json
with open("global.json", "r", encoding="utf-8") as f:
	data = json.load(f)
sdk = (data.get("sdk") or {})
version = sdk.get("version")
if not version:
	raise SystemExit(1)
print(version)
PY
}

load_project_setenv_if_present() {
	local prefix="$1"

	# Expect setenv.sh at: <repo>/.codex/setenv.sh
	local repo_root
	repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

	local setenv_path="${repo_root}/.codex/setenv.sh"
	if [ -f "${setenv_path}" ]; then
		step "${prefix}" "Loading project setenv.sh 🧬"
		# shellcheck source=/dev/null
		. "${setenv_path}"
		ok "${prefix}" "Loaded: ${setenv_path}"
	else
		warn "${prefix}" "No .codex/setenv.sh found; using defaults"
	fi
}

ensure_dotnet_sdk() {
	local prefix="$1"
	local sdk_version="$2"

	step "${prefix}" "Ensuring .NET SDK ${sdk_version} 🧰"

	export DOTNET_ROOT="${BRP_DOTNET_ROOT}"
	export PATH="${DOTNET_ROOT}:${PATH}"

	if [ -x "${DOTNET_ROOT}/dotnet" ] && "${DOTNET_ROOT}/dotnet" --list-sdks | grep -q "^${sdk_version}"; then
		ok "${prefix}" ".NET SDK ${sdk_version} already installed"
	else
		info "${prefix}" "Installing .NET SDK ${sdk_version}..."
		curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh
		chmod +x /tmp/dotnet-install.sh
		/tmp/dotnet-install.sh --version "${sdk_version}" --install-dir "${DOTNET_ROOT}"
		ok "${prefix}" "Installed .NET SDK ${sdk_version}"
	fi

	step "${prefix}" "Persisting dotnet PATH for future shells 🧷"

	cat >/etc/profile.d/dotnet.sh <<EOF
export DOTNET_ROOT="${DOTNET_ROOT}"
export PATH="\$DOTNET_ROOT:\$PATH"
EOF
	chmod 644 /etc/profile.d/dotnet.sh
	ok "${prefix}" "Wrote /etc/profile.d/dotnet.sh"

	ln -sf "${DOTNET_ROOT}/dotnet" /usr/local/bin/dotnet
	ok "${prefix}" "Linked /usr/local/bin/dotnet"
}

ensure_dotnet_runtime_channel() {
	# Example: ensure_dotnet_runtime_channel setup 7.0
	local prefix="$1"
	local channel="$2"

	if ! command_exists dotnet; then
		fail "${prefix}" "dotnet not found on PATH (ensure_dotnet_sdk must be called first)"
	fi

	step "${prefix}" "Ensuring .NET runtime ${channel} (for tools) 🧩"

	if dotnet --list-runtimes 2>/dev/null | grep -q "^Microsoft\.NETCore\.App ${channel}\."; then
		ok "${prefix}" ".NET runtime ${channel} already installed"
		return 0
	fi

	info "${prefix}" "Installing .NET runtime ${channel}..."
	curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh
	chmod +x /tmp/dotnet-install.sh

	/tmp/dotnet-install.sh --runtime dotnet --channel "${channel}" --install-dir "${DOTNET_ROOT}"

	ok "${prefix}" "Installed .NET runtime ${channel}"
	info "${prefix}" "dotnet --list-runtimes:"
	dotnet --list-runtimes
}

ensure_dotnet_runtimes_from_env() {
	local prefix="$1"

	if [ -z "${BRP_DOTNET_RUNTIMES}" ]; then
		warn "${prefix}" "BRP_DOTNET_RUNTIMES not set; skipping additional runtime installs"
		return 0
	fi

	local channel
	for channel in ${BRP_DOTNET_RUNTIMES}; do
		ensure_dotnet_runtime_channel "${prefix}" "${channel}"
	done
}

ensure_nuget_cache() {
	step "common" "Ensuring NuGet cache directory 📦"
	export NUGET_PACKAGES="${HOME}/.nuget/packages"
	mkdir -p "${NUGET_PACKAGES}"
	ok "common" "NuGet cache: ${NUGET_PACKAGES}"
}

ensure_bigredprof_github_nuget_source() {
	local prefix="$1"

	step "${prefix}" "Registering GitHub Packages NuGet source 🧾"

	if [ -z "${GITHUB_PAT_PACKAGE_REGISTRY:-}" ]; then
		fail "${prefix}" "GITHUB_PAT_PACKAGE_REGISTRY is required to restore private BigRedProf packages. Add it as a Codex environment secret."
	fi

	dotnet nuget remove source "GitHub.BigRedProf" >/dev/null 2>&1 || true

	dotnet nuget add source "https://nuget.pkg.github.com/BigRedProf/index.json" \
		--name "GitHub.BigRedProf" \
		--username "BigRedProf" \
		--password "${GITHUB_PAT_PACKAGE_REGISTRY}" \
		--store-password-in-clear-text \
		>/dev/null

	ok "${prefix}" "NuGet source registered: GitHub.BigRedProf"
}

restore_dotnet_tools_if_present() {
	local prefix="$1"

	step "${prefix}" "Restoring local dotnet tools 🧪"

	if [ -f ".config/dotnet-tools.json" ]; then
		dotnet tool restore
		ok "${prefix}" "dotnet tools restored"
	else
		warn "${prefix}" "No .config/dotnet-tools.json found; skipping tool restore"
	fi
}

log_list() {
	local prefix="$1"
	local label="$2"
	shift 2

	step "${prefix}" "${label}"
	if [ "$#" -eq 0 ]; then
		warn "${prefix}" "None found"
		return 0
	fi

	local item
	for item in "$@"; do
		info "${prefix}" "• ${item}"
	done
}

# ----------------------------
# "Dumb" dotnet wrappers (used by build.sh/test.sh)
# ----------------------------

dotnet_restore() {
	local prefix="$1"
	local target="$2"
	step "${prefix}" "dotnet restore ${target}"
	dotnet restore "${target}"
	ok "${prefix}" "restore OK: ${target}"
}

dotnet_build_release() {
	local prefix="$1"
	local target="$2"
	step "${prefix}" "dotnet build ${target} (${BRP_BUILD_CONFIGURATION})"
	dotnet build "${target}" -c "${BRP_BUILD_CONFIGURATION}" --no-restore
	ok "${prefix}" "build OK: ${target}"
}

dotnet_test_release() {
	local prefix="$1"
	local target="$2"
	step "${prefix}" "dotnet test ${target} (${BRP_BUILD_CONFIGURATION})"
	dotnet test "${target}" -c "${BRP_BUILD_CONFIGURATION}" --no-build
	ok "${prefix}" "test OK: ${target}"
}
