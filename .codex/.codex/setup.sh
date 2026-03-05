#!/usr/bin/env bash
set -euo pipefail

# Thin wrapper: project -> foundation
bash "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/foundation/setup.sh"
