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

manage_saved() {
    if ! compgen -G "$RESULTS_DIR/*.txt" >/dev/null; then
        dialog --title "Saved" --msgbox "No saved articles." 8 40
        return 0
    fi

    local saved_files=("$RESULTS_DIR"/*.txt)
    local saved_menu_items=()
    local idx=1
    local article_file article_heading

    for article_file in "${saved_files[@]}"; do
        article_heading=$(grep '^TITLE:' "$article_file" | cut -d'' -f2-)
        saved_menu_items+=("$idx" "${article_heading:-$(basename "$article_file")}")
        ((idx++))
    done 

    local picked_file_idx
    picked_file_idx=$(dialog --title "Saved Articles" --menu "Pick:" 20 70 10 "${saved_menu_items[@]}" 3>&1 1>&2 2>&3) || return 0

    local selected_file="${saved_files[$((picked_file_idx - 1))]}"
    [[ -z "$selected_file" ]] && return 0

    local file_action
    file_action=$(dialog --title "Action" --menu "Choose:" 14 50 4 \
        1 "Read" \
        2 "Export to Markdown" \
        3 "Delete" \
        4 "Bookmark" \
        3>&1 1>&2 2>&3) || return 0
    
    case "$file_action" in
        1)
            less "$selected_file"
            ;;
        2)
            export_to_markdown "$selected_file"
            ;;
        3)
            rm -f "$selected_file"
            dialog --title "Deleted" --msgbox "Removed." 8 30
            ;;
        4)
            article_heading=$(grep '^TITLE:' "$selected_file" | cut -d'' -f2-)
            [[ -n "$article_heading" ]] && add_bookmark "$article_heading"
            ;;
    esac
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

change_theme() {
    local theme_choice
    theme_choice=$(dialog --clear --title "Theme" --menu "Select:" 15 50 2 \
      1 "Dark" \
      2 "Light" \
      3>&1 1>&2 2>&3) || return 0
      
    case "$theme_choice" in
        1) THEME="dark" ;;
        2) THEME="light" ;;
        *) return 0 ;;
    esac 
    
    printf '%n\n' "$THEME" > "$THEME_FILE"
    apply_theme
    dialog --title "OK" --msgbox "Theme: $THEME" 8 30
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
        5) change_theme ;;
    esac
done