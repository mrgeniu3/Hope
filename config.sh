#!/bin/bash

# Paths 
HISTORY_FILE="$HOME/.wiki_tty_history"
LOG_FILE="$HOME/.wiki_tty.log"
RESULTS_DIR="$HOME/.wiki_tty_results"

# Language settings
WIKI_LANG="en"
WIKI_LANG_FILE="$HOME/.wiki_tty_lang"

# Load saved lanuage if exitsts 
if [[-f "$WIKI_LANG_FILE"]]; then
    WIKI_LANG=(cat"WIKI_LANG_FILE")

fi

# Create files/dirs if they don't exist
touch "$HISTORY_FILE" 2>/dev/null || true
touch "$LOG_FILE" 2>/dev/null || true
mkdir -p "$RESULTS_DIR" 2>/dev/null || true
