#!/bin/bash
# getvolumes.sh -- download the volumes from their GitHub releases into
# volumes/ (they are not part of the repository; see tools/volrelease.sh).
#
#     tools/getvolumes.sh                 every volume
#     tools/getvolumes.sh UCSD-C TOOLS    just these
#
# Uses only curl; no login is needed (the repository is public).
set -e
cd "$(dirname "$0")/.."
VOLS="BIGGY MASTER TCEXPCT TCEXTRA TCTESTS TCVERIF TOOLS U016.1_PCODE_ASSEM UCSD-C"
[ $# -gt 0 ] && VOLS="$*"
mkdir -p volumes
for name in $VOLS; do
    curl -fsSL -o volumes/$name.zip \
        https://github.com/Bio-Printer/UCSD-C/releases/download/vol-$name/$name.zip
    echo "volumes/$name.zip"
done
