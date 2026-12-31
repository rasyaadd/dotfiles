
#!/usr/bin/env bash

DAY=$(date +%u)
DATE=$(date +%d)
MONTH=$(date +%m)
YEAR=$(date +%Y)
TIME=$(date +%H:%M)

case "$DAY" in
    1) DAY_NAME="Monday" ;;
    2) DAY_NAME="Tuesday" ;;
    3) DAY_NAME="Wednesday" ;;
    4) DAY_NAME="Thursday" ;;
    5) DAY_NAME="Friday" ;;
    6) DAY_NAME="Saturday" ;;
    7) DAY_NAME="Sunday" ;;
esac

case "$MONTH" in
    01) MONTH_NAME="January" ;;
    02) MONTH_NAME="February" ;;
    03) MONTH_NAME="March" ;;
    04) MONTH_NAME="April" ;;
    05) MONTH_NAME="May" ;;
    06) MONTH_NAME="June" ;;
    07) MONTH_NAME="July" ;;
    08) MONTH_NAME="August" ;;
    09) MONTH_NAME="September" ;;
    10) MONTH_NAME="October" ;;
    11) MONTH_NAME="November" ;;
    12) MONTH_NAME="December" ;;
esac

FULL_DATE="${DATE} ${MONTH_NAME} ${YEAR}"

jq -cn \
    --arg time "$TIME" \
    --arg day "$DAY_NAME" \
    --arg date "$FULL_DATE" \
    '{
        text: (
            "<span font_family=\"Google Sans\" foreground=\"#FFFFFF\" size=\"28000\" weight=\"bold\">" +
            $day +
            "</span>\n" +
            "<span font_family=\"Google Sans\" foreground=\"#FFFFFF\" size=\"11000\" weight=\"bold\">" +
            $time +
            "</span>\n" +
            "<span font_family=\"Google Sans\" foreground=\"#FFFFFF\" alpha=\"48000\" size=\"10000\">" +
            $date +
            "</span>"
        )
    }'
