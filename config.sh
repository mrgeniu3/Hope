#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' #No Color ]]]]]

HISTORY_FILE="$HOME/.wiki_tty_history"
RESULTS_DIR="$HOME/.wiki_tty_results"

mkdir -p "$RESULTS_DIR"
touch "$HISTORY_FILE"
