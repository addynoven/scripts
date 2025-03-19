#!/usr/bin/env bash
#
# daily_move_one_boot.sh
# This script:
#   1) Checks if it has already run today (via a log file).
#   2) If not, moves exactly one folder from SOURCE_FOLDER to TARGET_FOLDER.
#   3) Commits and pushes to GitHub.
#   4) Logs that it ran today.
#
# Place or call this script from your system's startup routines.

# --------------------------
# CONFIGURATION
# --------------------------
SOURCE_FOLDER="/home/neon/programs/web dev"
TARGET_FOLDER="/home/neon/programs/web_dev"
GIT_REPO_PATH="/home/neon/programs/web_dev"  # Where .git lives
LOG_FILE="/home/neon/scripts/daily_push.log"

# --------------------------
# SCRIPT START
# --------------------------

# 1) Check if we've already run today
today=$(date +%Y-%m-%d)

# If today's date is found in the log, we skip
if grep -q "$today" "$LOG_FILE" 2>/dev/null; then
    echo "Already ran today. Exiting."
    exit 0
fi

# 2) Get the first folder in sorted order
FOLDER_TO_MOVE=$(ls -v "$SOURCE_FOLDER" 2>/dev/null | head -n 1)

# 3) If there are no folders left, log and exit
if [ -z "$FOLDER_TO_MOVE" ]; then
    echo "$(date): No folders left in '$SOURCE_FOLDER' to move." >> "$LOG_FILE"
    exit 0
fi

# 4) Move the folder
mv "$SOURCE_FOLDER/$FOLDER_TO_MOVE" "$TARGET_FOLDER/"
echo "Moved folder '$FOLDER_TO_MOVE' from '$SOURCE_FOLDER' to '$TARGET_FOLDER'."

# 5) Commit & push
cd "$GIT_REPO_PATH" || exit 1
git add "$FOLDER_TO_MOVE"
git commit -m "Add $FOLDER_TO_MOVE on $(date)"
git push
cd - >/dev/null 2>&1

# 6) Log today's run
echo "$(date): Moved '$FOLDER_TO_MOVE'." >> "$LOG_FILE"
