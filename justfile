# AI Station repo self-check
set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

status:
    git status -sb

check:
    bash -n scripts/setup-wireguard.sh
    bash -n scripts/ipad-display
    bash -n scripts/restic-offsite
    python3 -m json.tool config/services.example.json >/dev/null
    echo "✅ All scripts and JSON templates valid"
