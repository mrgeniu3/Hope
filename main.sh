#!/bin/bash

SCRIPT_DIR="(cd"(dirname "${BASH_SOURCE[0]}") && pwd)"

source "$SCRIPT_DIR/config.sh"
source "$SCRIPT_DIR/wiki_api.sh"

RED='\033[0;31m'
GREEN='\033[0;32m' 
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m']]]]]

show_history() {
    if [[ -s "$HISTORY_FILE" ]]; then
        dialog --title "Search History" --textbox "$HISTORY_FILE" 20 60
    else
        dialog --title "History" --msgbox "No history found." 10 40
        
    fi
    }
    