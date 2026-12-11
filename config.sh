#!/bin/bash

#1
HISTORY_FILE="$HOME/.wiki_tty_history"
LOG_FILE="$HOME/.wiki_tty.log"
RESULTS_DIR="$HOME/.wiki_tty_results"
WIKI_LANG_FILE="$HOME/.wiki_tty_lang"

#2
touch "$HISTORY_FILE" 2>/dev/null
touch "$LOG_FILE" 2>/dev/null
mkdir -p "$RESULTS_DIR" 2>/dev/null

#3
WIKI_LANG="en"
if [[ -f "$WIKI_LANG_FILE" ]]; then
    WIKI_LANG=$(cat "$WIKI_LANG_FILE")
fi

#4
THEME="${THEME:-dark}"

#16
BOOKMARKS_FILE="$HOME/.wiki_tty_bookmarks"
touch "$BOOKMARKS_FILE" 2>/dev/null