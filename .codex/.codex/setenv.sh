#!/usr/bin/env bash
set -euo pipefail

# ----------------------------
# Digihouse project settings
# ----------------------------

# net7.0 dotnet tools (prc) need a 7.x runtime.
export BRP_DOTNET_RUNTIMES="7.0"

# Build configuration
export BRP_BUILD_CONFIGURATION="Release"

# Explicit build solutions (ordered)
#export BRP_SOLUTIONS="./Api/digihouse-api.sln ./digihouse.sln"
export BRP_SOLUTIONS="./digihouse.sln"

# Test targets (adjust if Digihouse test strategy changes)
export BRP_TEST_TARGETS="./digihouse.sln"
