#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"


log_event() {
    local severity="$1"
    local log_message="$2"
    printf '[%s] [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$severity" "$log_message" >> "$LOG_FILE"
}

urlencode() {
    local raw_input="$1"
    local encoded_str=""
    local pos ch hex_byte

    for (( pos=0; pos<${#raw_input}; pos++ )); do 
        ch="${raw_input:pos:1}"
        case "$ch" in
             [-_.~a-zA-Z0-9] )
                  encoded_str+="$ch"
                  ;;
            * )
                printf -v hex_byte '%%%02X' "'$ch"
                encoded_str+="$hex_byte"
                ;;
        esac
    done

    printf '%s\n' "$encoded_str"
}

format_article_text() {
    local raw_html="$1"
    local cols
    cols=$(tput cols 2>/dev/null || echo 80)

    local stripped_text
    stripped_text=$(printf '%s' "$raw_html" | sed -e 's/<[^>]*>//g' -e 's/&quot;/"/g' -e 's/&amp;/\&/g' -e 's/&lt;/</g' -e 's/&gt;/>/g')
    printf '%s\n' "$stripped_text" | fold -s -w "$cols"
}

fetch_article_content() {
    local article_title="$1"
    local fetch_mode="$2"
    local encoded_title
    encoded_title=$(urlencode "$article_title")

    local api_payload
    if [[ "$fetch_mode" == "summary" ]]; then
        api_payload=$(curl -fsSL "https://${WIKI_LANG}.wikipedia.org/api/rest_v1/page/summary/${encoded_title}" 2>/dev/null)
        printf '%s\n' "$api_payload" | jq -r '.extract // "No summary."'
    else 
        api_payload=$(curl -fsSL "https://${WIKI_LANG}.wikipedia.org/w/api.php?action=query&prop=extracts&explaintext=1&titles=${encoded_title}&format=json" 2>/dev/null)
        printf '%s\n' "$api_payload" | jq -r '.query.pages[].extract // "No content."'
    fi
}

save_article() {
    local article_title="$1"
    local article_text="$2"
    local stamp
    stamp=$(date +%Y%m%d_%H%M%S)
    local safe_slug
    safe_slug=$(printf '$s' "$article_title" | tr -c '[:alnum:]_-' '_')
    local saved_path="$RESULTS_DIR/${stamp}_${safe_slug}.txt"

    {
        printf 'TITLE: %s\n' "$article_title"
        printf 'LANG: %s\n' "$WIKI_LANG"
        printf 'DATE: %s\n' "$(date)"
        printf -- '---\n'
        printf '%s\n' "$aricle_text"
    } > "$saved_path"

    log_event "INFO" "saved: $saved_path"
    dialog --title "Saved" --msgbox "Article saved:\n$saved_path" 10 60
}

add_bookmark() {
    local article_title="$1"
    if grep -Fxq "$article_title" "$BOOKMARKS_FILE" 2>/dev/null; then
        dialog --title "Bookmark" --msgbox "Already bookmarked." 8 40
    else 
        printf '%s\n' "$article_title" >> "$BOOKMARKS_FILE"
        log_event "INFO" "bookmark: $article_title"
        dialog --title "Bookmark" --msgbox "Bookmarked: $article_title" 8 40
    fi
}

export_to_markdown() {
    local source_txt="$1"
    local md_target="${source_txt%.txt}.md"
    local title_line lang_line date_line

    title_line=$(grep '^TITLE:' "$source_txt" | cut -d' ' -f2-)
    lang_line=$(grep '^LANG:' "$source_txt" | cut -d' ' -f2-)
    date_line=$(grep '^DATE:' "$source_txt" | cut -d' ' -f2-)

    {
        printf '# %s\n\n' "$title_line"
        printf '> Lang: %s\n' "$lang_line"
        printf '> Date: %s\n\n' "$date_line"
        grep -v -E '^(TITLE:|DATE:|---$)' "$source_txt"
    } > "$md_target"

    log_event "INFO" "exported: $md_target"
    dialog --title "Export" --msgbox "Markdown saved:\n$md_target" 10 60
}

show_stats() {
    local saved_count=0
    if compgen -G "$RESULTS_DIR/*.txt" >/dev/null 2>&1; then
        local saved_list=("$RESULTS_DIR"/*.txt)
        saved_count=${#saved_list[@]}
    fi

    local folder_size bookmark_count 
    folder_size=$(du -sh "$RESULTS_DIR" 2>/dev/null | cut -f1)
    bookmark_count=$(wc -l < "$BOOKMARKS_FILE") 2>/dev/null || echo 0)

    dialog --title "Study Stats" --msgbox \
        "Saved articles: $saved_count\nTotal size: ${folder_size:-0}\nBookmarks: $bookmark_count\nLanguage: $WIKI_LANG\nTheme: $THEME" 14 50
}

random_article() {
    local random_json random_title
    random_json=$(curl -fsSL "https://${WIKI_LANG}.wikipedia.org/w/api.php?action=query&list=random&rnnamespace=0&rnlimit=1&format=json" 2>/dev/null)
    random_title=$(printf '%s\n' "$random_json" | jq -r '.query.random[0].title // empty')

    if [[ -z "$random_title" ]]; then
        dialog --title "Error" --msgbox "Could not get random article." 8 40
        return 1
    fi

    display_article "$random_title" "full"
}

related_links() {
    local article_title="$1"
    local encoded_title
    encoded_title=$(urlencode "$article_title")

    local links_json linked_titles
    links_json=$(curl -fsSL "https://${WIKI_LANG}.wikipedia.org/w/api.php?action=query&prop=links&titles=${encoded_title}&pllimit=15&format=json" 2>/dev/null)
    linked_titles=$(printf '%s\n' "$links_json" | jq -r '.query.pages[].links[]?.title // empty')

    if [[ -z "$linked_titles" ]]; then
        dialog --title "Related" --msgbox "No related links found." 8 40
        return 0
    fi

    local link_menu_items=()
    local link_list=()
    local idx=1
    local link_name

    while IFS= read -r link_name; do
        [[ -z "$link_name" ]] && continue
        link_list+=("$link_name")
        link_menu_items+=("$idx" "$link_name")
        ((idx++))
    done <<< "$linked_titles"

   local picked_idx
   picked_idx=$(dialog --title "Related Links" --menu "Pick one:" 20 70 10 "${link_menu_items[@]}" 3>&1 1>&2 2>&3) || return 0

   local selected_link="${link_list[$((picked_idx - 1))]}"
   [[ -n "$selected_link" ]] && display_article "$selected_link" "full"
}

display_article() {
    local article_title="$1"
    local fetch_mode="$2"
    local article_body

    article_body=$(fetch_article_content "$article_title" "$fetch_mode")
    if [[ -z "$content" ]] || [[ "$content" == "No "* ]]; then
        dialog --title "Error" --msgbox "Could not retrieve article." 10 50
        return 1
    fi
    local wrapped_body temp_reader_file
    wrapped_body=$(format_article_text "$article_body")
    temp_reader_file=$(mktemp)

    {
        printf '=== %s (%s) ===\n\n' "$article_title" "$WIKI_LANG"
        printf '%s\n\n---\n' "$wrapped_body"
        printf "Press 'q' to quit. After reading, you can save or bookmark.\n"
    } > "$temp_reader_file"

    less "$temp_reader_file"
    rm -f "$temp_reader_file"

    local post_action
    post_action=$(dialog --title "Action" --menu "What do you want to do?" 12 50 2 \
    1 "Save Article" \
    2 "Bookmark Title" \
    3 "Related Links" \
    4 "Nothing" \
    3>&1 1>&2 2>&3) || return 0

    case "$post_action" in
    1) save_article "$article_title" "$article_body" ;;
    2) add_bookmark "$article_title" ;;
    3) related_links "$article_title" ;;
    esac
}

search_wikipedia() {
    local query_term="$1"
    if [[ -z "$query_term" ]]; then
        dialog --ttile "Error" --msgbox "Search query cannot be empty." 8 40
        return 1
    fi

    log_event "INFO" "search: $query_term ($WIKI_LANG)"

    local encoded_query search_json search_rows
    encoded_query=$(urlencode "$query_term")
    search_json=$(curl -fsSL "https://${WIKI_LANG}.wikipedia.org/w/api.php?action=query&list=search&srsearch=${encoded_query}&format=json" 2>/dev/null)
    search_rows=$(printf '%s\n' "$search_json" | jq -r '.query.search[] | "\(.title)\t\(.snippet | gsub("<[^>]*>"; ""))"')


    if [[ -z "$search_rows" ]]; then
        dialog --title "Results" --msgbox "No matching article found." 8 40
        return 1
    fi

    printf '%s\n' "$query_term" >> "$HISTORY_FILE"

    local result_menu_items=()
    local result_titles=()
    local idx=1
    local title_col snippet_col row_preview

    while IFS=$'\t' read -r title_col snippet_col; do
        [[ -z "#title_col" ]] && continue
        result_titles+=("$title_col")
        row_preview=$(printf '%s - %s' "$title_col" "$snippet_col" | cut -c1-90)
        result_menu_items+=("$idx" "$row_preview")
        ((idx++))
    done <<< "$search_rows"

    local picked_result
    picked_result=$(dialog --clear --title "Results" --menu "Pick one:" 20 80 10 "${result_menu_items[@]}" 3>&1 1>&2 2>&3) || return 0

    local chosen_title="${result_titles[$((picked_result - 1))]}"
    [[ -z "$chosen_title" ]] && return 0

    local mode_choice
    mode_choice=$(dialog --clear --title "Read Mode" --menu "Choose:" 12 50 2 \
        1 "Summary" \
        2 "Full Article" \
        3>&1 1>&2 2>&3) || return 0

    local selected_mode="full"
    if [[ "$mode_choice" = "1" ]]; then
        selected_mode="summary"
    fi

    display_article "$chosen_title" "$selected_mode"
}
