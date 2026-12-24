#!/usr/bin/env bash
# install-updater.sh — set up the daily self-update on one planespotter display.
#
# Run once, as the display's own user (not with sudo), after the tracker itself
# is installed and running:
#
#   bash install-updater.sh [--installed-commit SHA] [--healthcheck-url URL]
#
# --installed-commit  The fork commit the running ~/its-a-plane-python matches.
#                     Leave it out on a display installed from this fork's
#                     `release` branch: the current `release` commit is used.
#                     Give it on a display installed from an older copy, so the
#                     first update lays over every file changed since then.
# --healthcheck-url   This display's private check-in address. Stored in
#                     ~/.planespotter-update/healthcheck-url, readable only by
#                     this user. Never commit it.
#
# Safe to run again: each step replaces what it made before.

set -euo pipefail

FORK="https://github.com/dbower44022/plane-tracker-rgb-pi.git"
BRANCH="release"
STATE="$HOME/.planespotter-update"
SRC="$STATE/src"
BIN="$HOME/.local/bin/planespotter-update"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

INSTALLED=""
URL=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --installed-commit) INSTALLED="$2"; shift 2 ;;
    --healthcheck-url)  URL="$2"; shift 2 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

[[ $EUID -ne 0 ]] || { echo "Run as the display's own user, not with sudo." >&2; exit 1; }
[[ -f $HOME/its-a-plane-python/its-a-plane.py ]] \
  || { echo "No tracker at ~/its-a-plane-python; install it first." >&2; exit 1; }

mkdir -p "$STATE" "$HOME/.local/bin"

echo "==> source clone"
if [[ -d $SRC/.git ]]; then
  git -C "$SRC" fetch -q origin "$BRANCH"
else
  git clone -q --branch "$BRANCH" "$FORK" "$SRC"
fi
RELEASE="$(git -C "$SRC" rev-parse "origin/$BRANCH")"
INSTALLED="${INSTALLED:-$RELEASE}"
INSTALLED="$(git -C "$SRC" rev-parse --verify "$INSTALLED^{commit}")" \
  || { echo "Commit $INSTALLED is not in the fork's history." >&2; exit 1; }
git -C "$SRC" checkout -q --detach "$INSTALLED"
echo "$INSTALLED" >"$STATE/deployed-commit"
echo "    installed commit recorded: ${INSTALLED:0:7} (release is ${RELEASE:0:7})"

echo "==> updater"
install -m 755 "$HERE/planespotter-update" "$BIN"

if [[ -n $URL ]]; then
  echo "==> check-in address"
  ( umask 077; printf '%s\n' "$URL" >"$STATE/healthcheck-url" )
  chmod 600 "$STATE/healthcheck-url"
fi

echo "==> daily timer"
sudo tee /etc/systemd/system/planespotter-update.service >/dev/null <<EOF
[Unit]
Description=Planespotter daily update
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
User=$USER
ExecStart=$BIN
TimeoutStartSec=30min
EOF

sudo tee /etc/systemd/system/planespotter-update.timer >/dev/null <<EOF
[Unit]
Description=Run the planespotter update once a day

[Timer]
OnCalendar=*-*-* 03:30
OnBootSec=5min
RandomizedDelaySec=30min
Persistent=true

[Install]
WantedBy=timers.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now planespotter-update.timer
systemctl list-timers planespotter-update.timer --no-pager | head -3
echo "Done. Run it now with:  sudo systemctl start planespotter-update"
