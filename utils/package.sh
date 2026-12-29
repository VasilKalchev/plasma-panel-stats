#!/bin/sh
# Builds compact-stats-<version>.plasmoid from the committed HEAD:
#
#     utils/package.sh <folder>
#
# Install it with: kpackagetool6 -t Plasma/Applet -i compact-stats-<version>.plasmoid
set -eu
[ $# -eq 1 ] && [ -d "$1" ] || { echo "usage: $0 <folder for the package>" >&2; exit 2; }
to=$(cd "$1" && pwd)
cd "$(dirname "$0")/.."
version=$(git show HEAD:metadata.json | sed -n 's/^ *"Version": "\(.*\)",\{0,1\}$/\1/p')
[ -n "$version" ] || { echo "no Version in HEAD's metadata.json" >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || echo "warning: uncommitted changes are not included" >&2
out="$to/compact-stats-$version.plasmoid"
[ ! -e "$out" ] || { echo "$out exists already" >&2; exit 1; }
git archive --format=zip --output="$out" HEAD
echo "$out"
