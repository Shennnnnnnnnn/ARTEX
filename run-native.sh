#!/bin/sh
# Native (non-Docker) launcher for ARTEX on macOS.
#
# The three env vars are required for a local run:
#   ARTEX_SANDBOX=off        agent commands execute locally instead of per-task
#                            worker containers (degraded mode, loud banner)
#   ARTEX_ALLOW_UNISOLATED=1 the isolation self-test is fail-closed for a
#                            non-root server; this is the documented opt-out
#   ARTEX_JWT_KEY_DIR         point at ./keys (migrated from the docker named
#                            volume); without it KeyDir() defaults to the
#                            binary's directory and a fresh secret.key would
#                            break decryption of the DB-stored LLM keys
#
# Usage:
#   nohup ./run-native.sh >artex.log 2>&1 &     # persistent
#   ./run-native.sh                             # foreground (Ctrl-C to stop)
cd "$(dirname "$0")" || exit 1
export ARTEX_SANDBOX=off
export ARTEX_ALLOW_UNISOLATED=1
export ARTEX_JWT_KEY_DIR="$PWD/keys"
exec ./start.sh "$@"
