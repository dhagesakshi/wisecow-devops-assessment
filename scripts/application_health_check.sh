#!/usr/bin/env bash

set -uo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <application-url>"
    exit 2
fi

URL="$1"

echo "======================================"
echo "     APPLICATION HEALTH CHECK"
echo "======================================"
echo "Target URL: $URL"

if HTTP_STATUS=$(curl -sS -o /dev/null -w "%{http_code}" \
    --connect-timeout 5 \
    --max-time 10 \
    "$URL" 2>/dev/null); then

    if [[ "$HTTP_STATUS" =~ ^[23][0-9][0-9]$ ]]; then
        echo "Status: UP"
        echo "HTTP Code: $HTTP_STATUS"
        echo "Application is healthy."
        exit 0
    else
        echo "Status: DOWN"
        echo "HTTP Code: $HTTP_STATUS"
        echo "Application returned an unhealthy response."
        exit 1
    fi
else
    echo "Status: DOWN"
    echo "Error: Application is unreachable or connection timed out."
    exit 1
fi

echo "======================================"
