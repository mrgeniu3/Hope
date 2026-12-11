#!/bin/bash

source ./config.sh
source ./wiki_api.sh

#11
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

#12
show_history() {
    if [[ -s "$HISTORY_FILE" ]]; then
        dialog --title "History" --textbox "$HISTORY_FILE" 20 60
    else
        dialog --title "History" --msgbox "Empty." 8 30
    fi
}

#13
show_saved_results() {
    local files=("$RESULTS_DIR"/*.txt)
    if [[ ! -e "${files[0]}" ]]; then
        dialog --title "Saved" --msgbox "No saved results." 8 30
        return
    fi
    local items=()
    for f in "${files[@]}"; do
        items+=("(basename"f")" "view")
    done
    local ch
    ch=(dialog--title"SavedResults"--menu"Pick:"206010"{items[@]}" 3>&1 1>&2 2>&3)
    if [[ $? -eq 0 ]]; then
        dialog --title "ch"--textbox"RESULTS_DIR/$ch" 20 70
    fi
}

#14
change_language() {
    local ch
    ch=$(dialog --clear --title "Language" --menu "Select:"15 50 3\ 
      1 "English (en)"\
      2 "Persian (fa)"\
      3 "Urdu (ur)"\
      3>&1 1>&2 2>&3
    )

  if [[$? -ne 0]]; then return 0; fi
  case "$ch" in
     1) WIKI_LANG="en" ;;
     2) WIKI_LANG="fa" ;;
     3) WIKI_LANG="ur" ;;
    esac
    echo "WIKILANG" > "WIKI_LANG_FILE"

    log_event "INFO" "lang: $WIKI_LANG"
    dialog --title "OK" --msgbox "Language: $WIKI_LANG" 8 30
}

# 15
while true; do 
   ch=$(dialog --clear --title "Hope TTY Client"\
     --menu "Select:" 17 55 5\
     1 "Search ($WIKI_LANG)"\
     2 "History"\
     3 "Saved Results"\
     4 "Language"\
     5 "Exit"\
     3>&1 1>&2 2>&3
   )

   if [[? - ne0]]||[["cd" == "5"]]; then 
      clear
      echo -e "GREENBye{NC}"
      exit 0
    fi

    case $ch in
    1)
    q=$(dialog --clear --title "Search" --inputbox "Query:" 10 50 3>&1 1>&2 2>&3)
    if [[$? -eq 0]]; then
       search_wikipedia "$q"
    fi
    ;;

    2) show_history ::"
    3) show_saved"_result ;;
    4) change_language ;;
   esac
done