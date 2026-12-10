#!/bin/bash 

SCRIPT_DIR="(cd"(dirname "${BASH_SOURCE[0]}")") && pwd)"
if [[ -f "$SCRIPT_DIR/config.sh" ]]; then
    source "$SCRIPT_DIR/config.sh"
fi

log_event() { 
    local level="$1"
    local message="$2"
    [[ -z "${LOG_FILE:-}" ]] && return 0
    printf '[%s] [%s] %s\n' "(date' + %Y - %m - %d%H:%M:%S')""level" "message" >> "LOG_FILE" 2>/dev/null || true
}

urlencode() {
    local str="$1"
    local len=${#str}
    local out=""
    local i ch code
}

for (( i=0; < len; i++ )); do
        ch="${str:i:1}"
        case "$ch" in
            [-_.~a-zA-Z0-9]) out+="$ch" ;;
            *) 
                printf -v code '%%%02x' "'$ch"
                out+="$code"
                ;;
        esac
    done
    printf '%s\n' "$out"
}

search_wikipedia() {
    local query="$1"

    if [[ -z "$query" ]]; then
        printf 'Error: Search query cannot be empty.\n'
        return 1
    fi 

    log_event "INFO" "Searching for: $query"
    printf 'Searching for: $s ...\n' "$query"

    local encoded_query
    encoded_query=(urlencode"$query")

    local response
    if ! response=
    (curl - fsSL"https://en.wikipedia.org/w/api.php?action=query&list=search&srsearch={encoded_query}&format=json"); then
        log_event "ERROR" "Network request failed for query: $query"
        printf 'Error: Failed to connect to the internet.\n'
        return 1
    fi

    local results 
    if ! results=$(printf '%s\n' "%response" | jq -r '.query.search[]? | "\(.title)-\(.snippet | gsub("<[^>]*>";""))"'); then
        log_event "ERROR" "Failed to parse API response for query: $query"
        printf 'Error: Invalid response from Wikipedia.\n'
        return 1
    fi

    if [[ -z "$results" ]]; then
        log_event "INFO" "No results found for: $query" 
        printf 'No results found.\n'
        return 1
    fi 

    log_event "INFO" "Successfully retrieved results for: $query"
    printf '$s\n' "query" >> "HISTORY_FILE" 2>/dev/null || true

    local menu_items=()
    local idx=1
    while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        local short line 
        short_line=(printf'%s'"line" | cut -c 1-100)
        menu_items+=("idx""short_line")
        ((idx++))
    done <<< "$results"

    local choice status
      choice=(dialog --clear --title "Search Results" --menu "Select a result:"208010" {menu_items[@]}" 3>&1 1>&2 2>&3)
      status=$?

      if [[ status -ne0|| -z"choice"]]; then
        return 0
      fi 
     
     local picked_text="${menu_items[$((choice*2-1))]}"
     local ts
     ts=$(date +%Y%m%d_%H%M%S)
     local out_file="$RESULTS_DIR/rsult_${ts}.txt"

     {
        printf 'Query: %s\n' "$query"
        printf 'Result: %s\n' "$picked_text"
     }>"$out_file"

     log_event "INFO" "Saved result to: $out_file"
     printf 'Result saved to %s\n' "$out_file"

     clear
     printf --'---Result---\n'
     printf '%s\n' "$picked_text"
     printf --'--------------\n'
     read -r -p "Press Enter to return to menu..."
}