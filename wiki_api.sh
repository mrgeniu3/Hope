#!/bin/bash 

SCRIPT_DIR="(cd"(dirname "${BASH_SOURCE[0]}")") && pwd)"
if [[ -f "$SCRIPT_DIR/config.sh" ]]; then
    source "$SCRIPT_DIR/config.sh"
fi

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