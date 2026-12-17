#!/usr/bin/env bash
# Prints the README package table: one row per image folder, read from ghcr.io.
# Public tags are read anonymously, so this needs no personal access token.
# Usage: readme-table.sh OWNER   (run from the repository root)
set -euo pipefail
owner="${1:?usage: readme-table.sh OWNER}"

echo "| Package | Latest Version | Size | Last Updated |"
echo "|---------|----------------|------|--------------|"
rows=0

for dir in */; do
  package="${dir%/}"
  [ -f "$package/Dockerfile" ] || continue

  if ! token=$(curl -fsS "https://ghcr.io/token?scope=repository:$owner/$package:pull" | jq -er .token) ||
     ! tags=$(curl -fsS -H "Authorization: Bearer $token" "https://ghcr.io/v2/$owner/$package/tags/list?n=10000" | jq -r '.tags[]?'); then
    echo "::warning::Could not read tags for $package from ghcr.io, leaving it out" >&2
    continue
  fi

  # publish-docker tags every image with the build time as 0.YYDDD.HHMMSS, sometimes after an
  # upstream version (2.26.2-0.26161.194306). The last 12 characters sort by build time.
  latest=""
  while IFS= read -r tag; do
    [[ "$tag" =~ 0\.[0-9]{5}\.[0-9]{6}$ ]] || continue
    if [ -z "$latest" ] || [[ "${tag: -12}" > "${latest: -12}" ]]; then latest="$tag"; fi
  done <<< "$tags"
  if [ -z "$latest" ]; then
    echo "::warning::No build-stamped tag for $package, leaving it out" >&2
    continue
  fi

  stamp="${latest: -12}"   # YYDDD.HHMMSS, UTC
  updated=$(date -u -d "20${stamp:0:2}-01-01 +$((10#${stamp:2:3} - 1)) days ${stamp:6:2}:${stamp:8:2}:${stamp:10:2}" +%Y-%m-%dT%H:%M:%SZ)

  size=$(docker manifest inspect -v "ghcr.io/$owner/$package:$latest" 2>/dev/null |
    jq -c 'if type == "array" then .[] else . end' |
    jq -r '[ ( .Descriptor.platform | [ .os, .architecture, .variant, ."os.version" ] | del(..|nulls) | join("/") ), ( [ ( .OCIManifest // .SchemaV2Manifest ).layers[].size ] | add ) ] | join(" ")' |
    numfmt --to iec --format '%.2f' --field 2 | sort | column -t) || size="unknown"
  [ -n "$size" ] || size="unknown"

  echo "| $package | $latest | ${size//$'\n'/<br />} | $updated | "
  rows=$((rows + 1))
done

# An empty table would wipe the README, so fail instead.
if [ "$rows" -eq 0 ]; then
  echo "::error::No packages could be read from ghcr.io" >&2
  exit 1
fi
