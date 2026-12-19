#!/usr/bin/env bash
# Waymock uses calendar versioning (CalVer).
#
#   version name  YYYY.M.D      first release of the day   e.g. 2026.12.19
#                 YYYY.M.D.N    N-th extra release that day e.g. 2026.12.19.1
#   version code  YYYYMMDDNN    always increasing integer   e.g. 2026121900
#   git tag       v<name>                                   e.g. v2026.12.19
#
# Usage: tool/version.sh [YYYY-MM-DD]
# Prints shell assignments (NAME=..., CODE=..., TAG=...) for the given UTC date
# (default: today), counting existing tags so same-day releases stay unique.
set -euo pipefail

day="${1:-$(date -u +%Y-%m-%d)}"
IFS=- read -r y m d <<<"$day"
base="${y}.$((10#$m)).$((10#$d))"

n=$(git tag -l "v${base}" "v${base}.*" 2>/dev/null | wc -l | tr -d ' ')
if [ "$n" -eq 0 ]; then name="$base"; else name="${base}.${n}"; fi
code=$(printf '%04d%02d%02d%02d' "$((10#$y))" "$((10#$m))" "$((10#$d))" "$n")

echo "NAME=${name}"
echo "CODE=${code}"
echo "TAG=v${name}"
