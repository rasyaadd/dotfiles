
#!/usr/bin/env bash

DIR="$HOME/.config/waybar/weather"
CACHE="$DIR/weather-cache.json"
CACHE_TIME="$DIR/weather-cache-time"

CLOCK=$("$DIR/clock.sh" | jq -r '.text')

NOW=$(date +%s)
LAST=0

if [[ -f "$CACHE_TIME" ]]; then
    LAST=$(cat "$CACHE_TIME")
fi

[[ "$LAST" =~ ^[0-9]+$ ]] || LAST=0

AGE=$((NOW - LAST))

if [[ ! -s "$CACHE" ]] || (( AGE >= 900 )); then
    if "$DIR/weather.sh" > "$CACHE.tmp"; then
        mv "$CACHE.tmp" "$CACHE"
        printf '%s\n' "$NOW" > "$CACHE_TIME"
    else
        rm -f "$CACHE.tmp"
    fi
fi

WEATHER=$(jq -r '.text // "Weather unavailable"' "$CACHE" 2>/dev/null)
TOOLTIP=$(jq -r '.tooltip // "Weather unavailable"' "$CACHE" 2>/dev/null)

[[ -n "$WEATHER" && "$WEATHER" != "null" ]] || WEATHER="Weather unavailable"

jq -cn \
    --arg clock "$CLOCK" \
    --arg weather "$WEATHER" \
    --arg tooltip "$TOOLTIP" \
    '{
        text: (
            $clock +
            "\n" +
            "<span foreground=\"#FFFFFF\" alpha=\"35000\">━━━━━━━━━━</span>" +
            "\n" +
            $weather
        ),
        tooltip: $tooltip
    }'
