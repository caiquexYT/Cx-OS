#!/usr/bin/env sh
# Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).

cat ~/.local/state/cxos/sequences.txt 2>/dev/null

exec "$@"
