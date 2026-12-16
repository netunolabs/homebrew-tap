#!/usr/bin/env bash
# Prints `version=X.Y.Z` when npm has a newer orbitpack than the formula, or `version=`.
set -euo pipefail

package=$(mktemp "${TMPDIR:-/tmp}/orbitpack.XXXXXX")
trap 'rm -f "$package"' EXIT
status=$(curl -sS --retry 3 -o "$package" -w '%{http_code}' https://registry.npmjs.org/orbitpack/latest)

if [[ $status == 404 ]]; then
  echo "orbitpack is not on npm yet" >&2
  echo "version="
  exit 0
elif [[ $status != 200 ]]; then
  echo "npm answered $status" >&2
  exit 1
fi

latest=$(jq -er .version "$package")
if [[ ! $latest =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "npm has $latest, which is not a release" >&2
  echo "version="
  exit 0
fi

# Without a formula, 0.0.0 is the current one: npm has it only to hold the name.
current=0.0.0
if [[ -f Formula/orbitpack.rb ]]; then
  current=$(sed -nE 's|^ *url ".*/orbitpack-(.+)\.tgz"$|\1|p' Formula/orbitpack.rb)
fi

echo "npm has $latest, the formula has $current" >&2
if [[ $(printf '%s\n%s\n' "$latest" "$current" | sort -V | tail -n 1) == "$current" ]]; then
  echo "version="
else
  echo "version=$latest"
fi
