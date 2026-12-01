#!/usr/bin/env bash
# Τοπική εκκίνηση online δωματίων σε ένα τερματικό.
# 1) npm run build:rooms
# 2) npm run start:rooms και npm run dev σε δύο παράθυρα του ίδιου screen session
#
# Μέσα στο screen:
#   Ctrl-A, μετά n ή p   αλλαγή παραθύρου (rooms / vite)
#   Ctrl-A, μετά d       αποσύνδεση· οι διεργασίες συνεχίζουν
#   screen -r tavli      επιστροφή στο session
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SESSION="${TAVLI_SCREEN:-tavli}"
cd "$ROOT"

if ! command -v screen >/dev/null 2>&1; then
  echo "Χρειάζεται το screen. Εγκατάσταση: sudo apt install screen" >&2
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "Δεν βρέθηκε το npm." >&2
  exit 1
fi

echo "Build rooms server..."
npm run build:rooms

if screen -list 2>/dev/null | grep -q "[.]${SESSION}[[:space:]]"; then
  echo "Κλείνει το υπάρχον session «${SESSION}»..."
  screen -S "$SESSION" -X quit || true
  sleep 0.3
fi

# Το bash μένει ανοιχτό αν η διεργασία σταματήσει, ώστε να φαίνεται το σφάλμα.
screen -dmS "$SESSION" -t rooms \
  bash -c "cd $(printf '%q' "$ROOT") && npm run start:rooms; echo; echo 'Ο server σταμάτησε. Πάτα Enter για να κλείσει το παράθυρο.'; read -r"

screen -S "$SESSION" -X screen -t vite \
  bash -c "cd $(printf '%q' "$ROOT") && npm run dev; echo; echo 'Το Vite σταμάτησε. Πάτα Enter για να κλείσει το παράθυρο.'; read -r"

screen -S "$SESSION" -X caption always "%{= kw}[%n %t]  Ctrl-A n/p αλλαγή παραθύρου   Ctrl-A d αποσύνδεση"
screen -S "$SESSION" -X select 0

echo
echo "Τρέχουν rooms server και Vite στο screen session «${SESSION}»."
echo "Σύνδεση..."
exec screen -r "$SESSION"
