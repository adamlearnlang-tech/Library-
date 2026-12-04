#!/bin/sh
# ArabicLib launcher - same idea as KinAMP's startkinamp.sh (the GTK libraries
# come from the Kindle itself, nothing extra is bundled).
APP_DIR=/mnt/us/ArabicLib

alert() {
    T=$(printf '%s' "$1" | sed 's/"/\\"/g'); X=$(printf '%s' "$2" | sed 's/"/\\"/g')
    lipc-set-prop com.lab126.pillow pillowAlert '{ "clientParams":{ "alertId":"appAlert1", "show":true, "customStrings":[ { "matchStr":"alertTitle", "replaceStr":"'"$T"'" }, { "matchStr":"alertText", "replaceStr":"'"$X"'" } ] } }' 2>/dev/null
}

cd "$APP_DIR" || exit 1
export ARABICLIB_DIR="$APP_DIR"
LOG="$APP_DIR/arabiclib.log"
[ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 200000 ] && rm -f "$LOG"

if [ ! -f ./arabiclib ]; then
    alert "Arabic Library" "The program file 'arabiclib' is missing from $APP_DIR"
    exit 1
fi

echo "=== $(date) start" >> "$LOG"
./arabiclib >> "$LOG" 2>&1
code=$?
echo "=== exit code $code" >> "$LOG"
if [ $code -ne 0 ]; then
    alert "Arabic Library" "Stopped with error $code. See arabiclib.log in $APP_DIR"
fi
exit $code
