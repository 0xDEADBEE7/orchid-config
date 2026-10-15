#!/usr/bin/env bash
set -euo pipefail

root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
export STASH_DIR=${STASH_DIR:-"$root/.stash"}
stash_bin=${STASH_BIN:-stash}
