#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"


log_event() {
    local severity="$1"
    local log_message="$2"
    printf '[%s] [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$severity" "$log_message" >> "$LOG_FILE"
}


urlencode() {
    local str="$1"
    local out=""
    local i c hex
    for (( i=0; i<${#str}; i++ )); do
        c="${str:$i:1}"
        case "$c" in
            [-_.~a-zA-Z0-9] ) out+="$c" ;;
            * ) printf -v hex '%%%02x' "'$c"; out+="$hex" ;;
        esac
    done
    echo "$out"
}


format_article_text() {
    local raw="$1"
    local w
    w=$(tput cols 2>/dev/null || echo 80)
    local clean
    clean=$(echo "$raw" | sed -e 's/<[^>]*>//g')
    echo "$clean" | fold -s -w "$w"
}


fetch_article_content() {
    local title="$1"
    local mode="$2"
    local enc
    enc=$(urlencode "$title")
    local out
    if [[ "$mode" == "summary" ]]; then
        out=$(curl -s "https://${WIKI_LANG}.wikipedia.org/api/rest_v1/page/summary/${enc}")
        echo "$out" | jq -r '.extract // "No summary."'
    else
        out=$(curl -s "https://${WIKI_LANG}.wikipedia.org/w/api.php?action=query&prop=extracts&explaintext=1&titles=${enc}&format=json")
        echo "$out" | jq -r '.query.pages[].extract // "No content."'
    fi
}


display_article() {
    local title="$1"
    local mode="$2"
    local content
    content=$(fetch_article_content "$title" "$mode")
    if [[ -z "$content" ]] || [[ "$content" == "No "* ]]; then
        dialog --title "Error" --msgbox "Could not retrieve article." 10 50
        return
    fi
    local fmt
    fmt=$(format_article_text "$content")
    local tmp
    tmp=$(mktemp)
    {
        echo "=== $title ($WIKI_LANG) ==="
        echo ""
        echo "$fmt"
    } > "$tmp"
    less "$tmp"
    rm -f "$tmp"
}


search_wikipedia() {
    local q="$1"
    if [[ -z "$q" ]]; then
        echo "Error: empty query"
        return 1
    fi

    log_event "INFO" "search: $q ($WIKI_LANG)"

    local encoded_q
    encoded_q=$(urlencode "$q")
    local resp
    resp=$(curl -s "https://${WIKI_LANG}.wikipedia.org/w/api.php?action=query&list=search&srsearch=${encoded_q}&format=json")

    local results
    results=$(echo "$resp" | jq -r '.query.search[] | "\(.title) - \(.snippet | gsub("<[^>]*>"; ""))"')

    if [[ -z "$results" ]]; then
        echo "No results."
        return 1
    fi

    echo "$q" >> "$HISTORY_FILE"

    local items=()
    local titles=()
    local i=1
    while IFS= read -r line; do
        items+=("$i" "$(echo "$line" | cut -c1-90)")
        titles+=("$(echo "$line" | cut -d'-' -f1 | sed 's/ *$//')")
        ((i++))
    done <<< "$results"

    local ch
    ch=$(dialog --clear --title "Results" --menu "Pick one:" 20 80 10 "${items[@]}" 3>&1 1>&2 2>&3)
    if [[ $? -ne 0 ]]; then
        return 0
    fi

    local sel="${titles[$((ch-1))]}"

    local mode
    mode=$(dialog --clear --title "Read Mode" --menu "Choose:" 12 50 2 \
        1 "Summary" \
        2 "Full Article" \
        3>&1 1>&2 2>&3)
    if [[ $? -ne 0 ]]; then
        return 0
    fi

    local m
    if [[ "$mode" == "1" ]]; then m="summary"; else m="full"; fi

    display_article "$sel" "$m"
}