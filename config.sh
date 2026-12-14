#!/bin/bash

# Guard against state resets when multiple scripts source config.sh
if [[ -n "${_HOPE_TTY_CONFIG_LOADED:-}" ]]; then
    return 0
fi 
_HOPE_TTY_CONFIG_LOADED=1


HISTORY_FILE="$HOME/.wiki_tty_history"
LOG_FILE="$HOME/.wiki_tty.log"
RESULTS_DIR="$HOME/.wiki_tty_results"
BOOKMARKS_FILE="$HOME/.wiki_tty_bookmarks"
WIKI_LANG_FILE="$HOME/.wiki_tty_lang"
THEME_FILE="$HOME/.wiki_tty_theme"

mkdir -p "$RESULTS_DIR" 2>/dev/null
touch "$HISTORY_FILE" "$LOG_FILE" "$BOOKMARKS_FILE" 2>/dev/null


WIKI_LANG="en"
if [[ -s "$WIKI_LANG_FILE" ]]; then
    WIKI_LANG=$(<"$WIKI_LANG_FILE")
fi


THEME="dark"
if [[ -s "$THEME_FILE" ]]; then
    THEME=$(<"$THEME_FILE")
fi

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

apply_theme() {
    if [[ "$THEME" == "light" ]]; then
        export DIALOGRC="$HOME/.dialogrc_light"
        cat > "$DIALOGRC" <<'EOF'
use_shadow = OFF
screen_color = (CYAN,BLACK,ON)
title_color = (BLUE,BLACK,ON)
border_color = (BLACK,BLACK,ON)
button_color = (BLACK,CYAN,ON)
EOF
    else
        export DIALOGRC="$HOME/.dialogrc_dark"
        cat > "$DIALOGRC" <<'EOF'
use_shadow = ON
screen_color = (WHITE,BLUE,ON)
title_color = (YELLOW,BLUE,ON)
border_color = (WHITE,BLUE,ON)
button_color = (BLACK,WHITE,ON)
EOF
    fi
}
apply_theme