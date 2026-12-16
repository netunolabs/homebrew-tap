#!/usr/bin/env bash
# Fails unless ci.yml of the main branch of orbitpack built this version of the npm package.
# A version number that matches a tag proves nothing when someone else holds the npm account.
set -euo pipefail

version=$1
registry=https://registry.npmjs.org
work=$(mktemp -d "${TMPDIR:-/tmp}/orbitpack.XXXXXX")
trap 'rm -rf "$work"' EXIT

curl -fsSL --retry 3 -o "$work/orbitpack.tgz" "$registry/orbitpack/-/orbitpack-$version.tgz"
curl -fsSL --retry 3 "$registry/-/npm/v1/attestations/orbitpack@$version" |
  jq -c '.attestations[] | select(.predicateType == "https://slsa.dev/provenance/v1").bundle' \
    >"$work/provenance.jsonl"

gh attestation verify "$work/orbitpack.tgz" \
  --bundle "$work/provenance.jsonl" --digest-alg sha512 \
  --repo netunolabs/orbitpack \
  --signer-workflow netunolabs/orbitpack/.github/workflows/ci.yml \
  --source-ref refs/heads/main
