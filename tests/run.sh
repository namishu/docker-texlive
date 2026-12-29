#!/bin/sh
set -eu
docker run --rm --network none -i "$1" sh -s < tests/check.sh
