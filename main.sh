#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/config.sh"
source "$SCRIPT_DIR/wiki_api.sh"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

show_history() {
    if [[ -s "$HISTORY_FILE" ]]; then
        dialog --title "Search History" --textbox "$HISTORY_FILE" 20 60
    else
        dialog --title "History" --msgbox "No history found." 10 40
    fi
}

show_saved_results() {
    local files=("$RESULTS_DIR"/*.txt)
    if [[ ! -e "${files[0]}" ]]; then
        dialog --title "Saved Results" --msgbox "No saved results found." 10 40
        return
    fi

    local menu_items=()
    for file in "${files[@]}"; do
        local name
        name=$(basename "$file")
        menu_items+=("$name" "View this result")
    done

    local choice
    choice=$(dialog --title "Saved Results" --menu "Select a file:" 20 60 10 "${menu_items[@]}" 3>&1 1>&2 2>&3)
    if [[ $? -eq 0 && -n "$choice" ]]; then
        dialog --title "Content: $choice" --textbox "$RESULTS_DIR/$choice" 20 70
    fi
}

while true; do
    CHOICE=$(dialog --clear --title "Wikipedia TTY Client" \
        --menu "Select an option:" 15 50 4 \
        1 "Search Wikipedia" \
        2 "View Search History" \
        3 "View Saved Results" \
        4 "Exit" \
        3>&1 1>&2 2>&3)

    if [[ $? -ne 0 ]] || [[ "$CHOICE" == "4" ]]; then
        clear
        echo -e "${GREEN}Goodbye!${NC}"
        exit 0
    fi

    case "$CHOICE" in
        1)
            QUERY=$(dialog --clear --title "Search" --inputbox "Enter search query:" 10 50 3>&1 1>&2 2>&3)
            if [[ $? -eq 0 ]]; then
                search_wikipedia "$QUERY"
            fi
            ;;
        2)
            show_history
            ;;
        3)
            show_saved_results
            ;;
    esac
done