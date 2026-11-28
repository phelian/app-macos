#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

version="$1"
url="https://github.com/immurok/app-macos/releases/download/v${version}/immurok-${version}.pkg"
digest=$(curl --fail --silent --show-error --location "${url}" | openssl dgst -sha256 -binary | base64)

printf '{\n  "version": "%s",\n  "hash": "sha256-%s"\n}\n' "${version}" "${digest}" > release.json
