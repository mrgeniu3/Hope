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
        echo -e "REDError: Search query can not be empty.{NC}"
        return 1
    fi

    echo -e "${YELLOW}Searching for: query...{Nc}"

    local encoded_query
    encoded_query=(urlencode"query")
    
    local response
    if ! response=
    (curl - fsSL"https://en.wikipedia.org/w/api.php?action = query&list = search&srsearch= {encoded_query}&format=json"); then
        echo -e "REDError: Failed to reach Wikipedia.{NC}"
        return 1
    filt

    local results
    results=$(printf '%s\n'"$response" |jq -r'.query.search[]? |"\(.title)-\(.snippet| gsub("<[^>]*>";""))"')

    if [[ -z "$results" ]]; then
        echo -e "RED No results found.{NC}"
        return 1
    fi

    printf '%s\n'"query" >> "HISTORY_FILE"

    local menu_items=()
    local idx=1
    while IFS= read -r line; do
        [[ -z "$line" ]]&& continue
        local short_line
        short_line=(printf'%s'"line" |cut -c 1-100)
        menu_items+=("idx""short_line")
        ((idx++))
    done <<< "$results"

    local choice status 

    choice=(dialog --clear --title"Search Results" --menu"Selectaresult:"208010"{menu_items[@]}" 3>&1 1>&2 2>&3)
    status=$?
    
    if [[status - ne0|| - z"choice"]]; then
       return 0
    fi

    local picked_text="${menu_items[$((choice*2-1))]}"
    local ts
    ts=$(date +%Y%m%d_%H%M%S)
    local out_file="$RESULTS_DIR/result_${ts}.txt"

    {
        echo "Query: $query"
        echo "Result: $picked_text"
    
    }> "$out_file"

    echo -e "${GREEN}Result saved to out file{NC}"

    clear
    echo -e "BLUE ---ResultDetails---{NC}"
    printf '%s\n'"$picked_text"
    echo -e "BLUE -------------------{NC}"
    read -r -p "Press Enter to return to menu..." 
}
