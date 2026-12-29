#!/bin/sh
# Installs the widget from this working tree and restarts plasmashell.
#
#     utils/deploy.sh [--no-restart]
set -eu
cd "$(dirname "$0")/.."
case "${1-}" in "" | --no-restart) ;; *) echo "usage: $0 [--no-restart]" >&2; exit 2 ;; esac

id=$(sed -n 's/^ *"Id": "\(.*\)",\{0,1\}$/\1/p' metadata.json)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cp -R metadata.json LICENSE README.md contents "$tmp/"
if kpackagetool6 -t Plasma/Applet -s "$id" >/dev/null 2>&1; then mode=-u; else mode=-i; fi
kpackagetool6 -t Plasma/Applet $mode "$tmp"
[ "${1-}" = --no-restart ] || systemctl --user restart plasma-plasmashell.service
