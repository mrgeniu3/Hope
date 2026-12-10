#!/bin/bash

[[ -n "${_WIKI_CONFIG_LOADED:-}" ]]&& return 0
_WIKI_CONFIG_LOADED=1

HISTORY_FILE="$HOME/.wiki_tty_history"
LOG_FILE="$HOME/.wiki_tty.log"
RESULTS_FILE="$HOME/.wiki_tty_results"

touch "$HISTORY_FILE" "$LOG_FILE" 2>/dev/null || true
touch "$LOG_FILE" 2>/dev/null || true
mkdir -p "$RESULTS_DIR" 2>/dev/null || true
