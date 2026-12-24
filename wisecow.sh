#!/usr/bin/env bash

set -euo pipefail

SRVPORT=4499

prerequisites() {
    for cmd in cowsay fortune nc; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "Missing dependency: $cmd"
            exit 1
        fi
    done
}

handleRequest() {
    local wisdom body content_length

    wisdom=$(fortune)
    body="<pre>$(cowsay "$wisdom")</pre>"

    content_length=$(printf '%s' "$body" | wc -c)

    printf 'HTTP/1.1 200 OK\r\n'
    printf 'Content-Type: text/html; charset=utf-8\r\n'
    printf 'Content-Length: %s\r\n' "$content_length"
    printf 'Connection: close\r\n'
    printf '\r\n'
    printf '%s' "$body"
}

main() {
    prerequisites

    echo "Wisdom served on port=$SRVPORT..."

    while true; do
        handleRequest | nc -lN "$SRVPORT"
    done
}

main
