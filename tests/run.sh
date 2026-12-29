#!/bin/sh
set -eu
fonts=$(mktemp -d)
trap 'rm -rf "$fonts"' EXIT
chmod 755 "$fonts"
for weight in Light Medium; do
    file="LXGWWenKai-$weight.ttf"
    curl --retry 3 -fsSL -o "$fonts/$file" \
        "https://github.com/lxgw/LxgwWenKai/releases/download/v1.530/$file"
    chmod 644 "$fonts/$file"
done
docker run --rm --network none -v "$fonts:/fonts:ro" -i "$1" sh -s < tests/check.sh
