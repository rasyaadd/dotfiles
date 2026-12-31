
#!/usr/bin/env bash

LAT="-6.2088"
LON="106.8456"

API="https://api.open-meteo.com/v1/forecast"

DATA=$(curl -fsS --max-time 10 \
"${API}?latitude=${LAT}&longitude=${LON}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1")

if [ $? -ne 0 ] || [ -z "$DATA" ]; then
    jq -cn '{
        text: "Weather unavailable",
        tooltip: "Unable to fetch weather data",
        class: "error"
    }'
    exit 0
fi

TEMP=$(jq -r '.current.temperature_2m | round' <<< "$DATA")
FEELS=$(jq -r '.current.apparent_temperature | round' <<< "$DATA")
HUMIDITY=$(jq -r '.current.relative_humidity_2m' <<< "$DATA")
WIND=$(jq -r '.current.wind_speed_10m | round' <<< "$DATA")
CODE=$(jq -r '.current.weather_code' <<< "$DATA")
MAX=$(jq -r '.daily.temperature_2m_max[0] | round' <<< "$DATA")
MIN=$(jq -r '.daily.temperature_2m_min[0] | round' <<< "$DATA")

case "$CODE" in
    0)
        ICON="󰖙"
        CONDITION="Clear sky"
        CLASS="clear-sky"
        ICON_COLOR="#FFCA65"
        ;;
    1|2)
        ICON="󰖕"
        CONDITION="Partly cloudy"
        CLASS="partly-cloudy"
        ICON_COLOR="#F4C76B"
        ;;
    3)
        ICON="󰖐"
        CONDITION="Overcast"
        CLASS="overcast"
        ICON_COLOR="#A9B9CF"
        ;;
    45|48)
        ICON="󰖑"
        CONDITION="Foggy"
        CLASS="foggy"
        ICON_COLOR="#B8C5D5"
        ;;
    51|53|55|56|57)
        ICON="󰖗"
        CONDITION="Drizzle"
        CLASS="drizzle"
        ICON_COLOR="#83C5F4"
        ;;
    61|63|65|66|67|80|81|82)
        ICON="󰖖"
        CONDITION="Rainy"
        CLASS="rainy"
        ICON_COLOR="#65B5F5"
        ;;
    71|73|75|77|85|86)
        ICON="󰖘"
        CONDITION="Snow"
        CLASS="snow"
        ICON_COLOR="#A8DFFF"
        ;;
    95|96|99)
        ICON="󰖓"
        CONDITION="Thunderstorm"
        CLASS="thunderstorm"
        ICON_COLOR="#C5A5FF"
        ;;
    *)
        ICON="󰖐"
        CONDITION="Unknown"
        CLASS="unknown"
        ICON_COLOR="#B8C5D5"
        ;;
esac

TOOLTIP=$(printf '%s\n' \
    "Jakarta, Indonesia" \
    "$CONDITION" \
    "Feels like: ${FEELS}°C" \
    "Humidity: ${HUMIDITY}%" \
    "Wind: ${WIND} km/h" \
    "High: ${MAX}°C / Low: ${MIN}°C")

jq -cn \
    --arg icon "$ICON" \
    --arg icon_color "$ICON_COLOR" \
    --arg temp "${TEMP}°C" \
    --arg condition "$CONDITION" \
    --arg location "Jakarta, Indonesia" \
    --arg tooltip "$TOOLTIP" \
    --arg class "$CLASS" \
    '{
        text: (
            "<span font_family=\"Symbols Nerd Font\" foreground=\"" +
            $icon_color +
            "\" size=\"32000\">" +
            $icon +
            "</span>\n" +
            "<span font_family=\"Google Sans\" foreground=\"#FFFFFF\" size=\"24000\" weight=\"bold\">" +
            $temp +
            "</span>\n" +
            "<span font_family=\"Google Sans\" foreground=\"#FFFFFF\" size=\"11000\">" +
            $condition + " · " + $location +
            "</span>"
        ),
        tooltip: $tooltip,
        class: $class
    }'
