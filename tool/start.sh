#!/bin/sh
# Serves the app and opens it in the default browser. Run by `npm start`.
# Flutter's own Chrome mode (-d chrome) is not used: it quits whenever its
# debug connection to the browser drops.
cd "$(dirname "$0")/.." || exit 1
PATH="$PATH:$HOME/development/flutter/bin"
# Not 3000: Ash Maal keeps an offline copy of itself in the browser for that
# address, which would open instead of this app.
port="${PORT:-3456}"
url="http://localhost:$port"

if curl -s -o /dev/null "$url"; then
  echo "Port $port is already in use. If the app is already running, open $url"
  echo "Otherwise use another port: PORT=3457 npm start"
  exit 1
fi

echo "Starting. The browser opens in about a minute: $url"
(
  tries=0
  until curl -s -o /dev/null "$url"; do
    tries=$((tries + 1))
    [ "$tries" -ge 180 ] && exit
    sleep 1
  done
  if command -v xdg-open >/dev/null; then xdg-open "$url"; else open "$url"; fi
) >/dev/null 2>&1 &
opener=$!
trap 'kill $opener 2>/dev/null' EXIT

flutter run -d web-server --web-port "$port" --no-web-resources-cdn "$@"
