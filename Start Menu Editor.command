#!/bin/bash
# Double-click to run the Voyage Shabour menu editor on this Mac.
# Everyone on the same Wi-Fi/network opens the address printed below.
cd "$(dirname "$0")" || exit 1

if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 is not installed. Install it from https://www.python.org/downloads/ then run this again."; read -r -p "Press Enter to close"; exit 1
fi

# First run: create a private Python environment and install the app's packages.
if [ ! -d .venv ]; then
  echo "First run: installing (about a minute)..."
  python3 -m venv .venv && .venv/bin/pip install -q -r requirements.txt || { echo "Install failed."; read -r -p "Press Enter to close"; exit 1; }
fi

# Shared password + cookie key live in .env (never committed to git).
if [ ! -f .env ]; then
  read -r -s -p "Choose the shared password for the editor: " PW; echo
  { echo "APP_PASSWORD=$PW"; echo "FLASK_SECRET_KEY=$(python3 -c 'import secrets;print(secrets.token_hex(32))')"; } > .env
  chmod 600 .env
fi
set -a; . ./.env; set +a

IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null)
echo
echo "Menu editor is running. Keep this window open."
echo "  On this Mac:        http://localhost:5050"
[ -n "$IP" ] && echo "  Other computers:    http://$IP:5050   (same Wi-Fi/network)"
echo "Press Ctrl+C to stop."
echo
exec .venv/bin/gunicorn app:app --bind 0.0.0.0:5050 --workers 1 --threads 4 --timeout 60
