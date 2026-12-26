#!/bin/bash
# volrelease.sh -- put rebuilt volumes on GitHub as release downloads.
#
# The volumes (volumes/NAME.zip, built by tools/mkvolume.py, mkbiggy.py,
# mkverify.py ...) are not committed: each has its own release, tagged
# vol-NAME, and its zip is the release's download. Uploading again replaces
# the old zip, so GitHub keeps only the newest copy of each volume and the
# repository stays small. Only the volumes that changed need uploading.
#
#     tools/volrelease.sh UCSD-C TOOLS     upload volumes/UCSD-C.zip and volumes/TOOLS.zip
#     tools/volrelease.sh --all            upload every volumes/*.zip
#
# Needs the GitHub CLI (gh), logged in with push access to Bio-Printer/UCSD-C.
set -e
cd "$(dirname "$0")/.."
REPO=Bio-Printer/UCSD-C
if [ "$1" = "--all" ]; then
    set -- $(ls volumes/*.zip | sed 's#volumes/##; s#\.zip$##')
fi
[ $# -gt 0 ] || { echo "usage: tools/volrelease.sh NAME ... | --all"; exit 1; }
for name in "$@"; do
    zip=volumes/$name.zip
    [ -f "$zip" ] || { echo "volrelease: no $zip"; exit 1; }
    notes="Volume $name"
    [ -f volumes/$name.txt ] && notes="$(printf 'Volume %s\n\n```\n%s\n```' "$name" "$(cat volumes/$name.txt)")"
    if gh release view "vol-$name" -R $REPO >/dev/null 2>&1; then
        gh release upload "vol-$name" "$zip" --clobber -R $REPO
        gh release edit "vol-$name" --notes "$notes" -R $REPO >/dev/null
    else
        gh release create "vol-$name" "$zip" --title "Volume $name" --notes "$notes" -R $REPO
    fi
    echo "vol-$name: $zip uploaded"
done
