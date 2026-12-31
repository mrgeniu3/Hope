#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}") && pwd)"
source "$SCRIPT_DIR/config.sh"
source "$SCRIPT_DIR/wiki_api.sh"


show_history() {
    if [[ -s "$HISTORY_FILE" ]]; then
        dialog --title "History" --textbox "$HISTORY_FILE" 20 60
    else
        dialog --title "History" --msgbox "Empty." 8 30
    fi
}

check_deps() {
    local missing_pkgs=()
    local required_cmd 

    for required_cmd in curl jq dialog less; do
        if ! command -v "$required_cmd" >/dev/null 2>&1; then
            missing_pkgs+=("$required_cmd")
        fi 
    done 

    if [[ ${#missing_pkgs[@]} -gt 0 ]]; then
        printf 'Missing: %s\n' "${missing_pkgs[*]}"
        printf 'Install with: sudo apt install %s\n' "${missing_pkgs[*]}"
        exit 1
    fi 
}

show_saved_results() {
    local files=("$RESULTS_DIR"/*.txt)
    if [[ ! -e "${files[0]}" ]]; then
        dialog --title "Saved" --msgbox "No saved results." 8 30
        return
    fi
    local items=()
    for f in "${files[@]}"; do
        items+=("$(basename "$f")" "view")
    done
    local ch
    ch=$(dialog --title "Saved Results" --menu "Pick:" 20 60 10 "${items[@]}" 3>&1 1>&2 2>&3)
    if [[ $? -eq 0 && -n "$ch" ]]; then
        dialog --title "$ch" --textbox "$RESULTS_DIR/$ch" 20 70
    fi
}

change_language() {
    local ch
    ch=$(dialog --clear --title "Language" --menu "Select:" 15 50 3 \
      1 "English (en)" \
      2 "Persian (fa)" \
      3 "Urdu (ur)" \
      3>&1 1>&2 2>&3)

    if [[ $? -ne 0 ]]; then
        return 0
    fi

    case "$ch" in
        1) WIKI_LANG="en" ;;
        2) WIKI_LANG="fa" ;;
        3) WIKI_LANG="ur" ;;
        *) return 0 ;;
    esac

    echo "$WIKI_LANG" > "$WIKI_LANG_FILE"

    log_event "INFO" "lang: $WIKI_LANG"
    dialog --title "OK" --msgbox "Language: $WIKI_LANG" 8 30
}

while true; do
    ch=$(dialog --clear --title "Hope TTY Client" \
      --menu "Select:" 17 55 5 \
      1 "Search ($WIKI_LANG)" \
      2 "History" \
      3 "Saved Results" \
      4 "Language" \
      5 "Exit" \
      3>&1 1>&2 2>&3)

    if [[ $? -ne 0 ]] || [[ "$ch" == "5" ]]; then
        clear
        echo -e "${GREEN}Bye${NC}"
        exit 0
    fi

    case "$ch" in
        1)
            q=$(dialog --clear --title "Search" --inputbox "Query:" 10 50 3>&1 1>&2 2>&3)
            if [[ $? -eq 0 && -n "$q" ]]; then
                search_wikipedia "$q"
            fi
            ;;
        2) show_history ;;
        3) show_saved_results ;;
        4) change_language ;;
    esac
done