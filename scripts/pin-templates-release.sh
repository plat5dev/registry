#!/usr/bin/env bash
# Pin every plat5dev/templates entry in registry.yml to an immutable release tag
# and its verified SHA-256 archive digest.
#
# Usage:
#   ./scripts/pin-templates-release.sh <tag> [registry-file]
#
# Example:
#   ./scripts/pin-templates-release.sh v0.1.0
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage: pin-templates-release.sh <tag> [registry.yml]

Fetches https://github.com/plat5dev/templates/archive/refs/tags/<tag>.tar.gz,
computes its SHA-256 digest, and rewrites all plat5dev/templates//... entries
in registry.yml with @<tag> and sha256: <hex>.
EOF
  exit 2
}

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
  usage
fi

tag="$1"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${script_dir}/.." && pwd)"
registry_file="${2:-${repo_root}/registry.yml}"

if ! printf '%s' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.-]+)?$'; then
  echo "error: tag must look like a release tag (e.g. v0.1.0), got: ${tag}" >&2
  exit 1
fi

if [ ! -f "$registry_file" ]; then
  echo "error: registry file not found: ${registry_file}" >&2
  exit 1
fi

archive_url="https://github.com/plat5dev/templates/archive/refs/tags/${tag}.tar.gz"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT
archive_path="${tmp_dir}/templates-${tag}.tar.gz"

echo "Fetching ${archive_url}..." >&2
curl -fsSL "$archive_url" -o "$archive_path"

# Verify the downloaded file is a valid gzip archive.
if ! gzip -t "$archive_path" 2>/dev/null; then
  echo "error: downloaded file from ${archive_url} is not a valid gzip archive" >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  sha256="$(sha256sum "$archive_path" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  sha256="$(shasum -a 256 "$archive_path" | awk '{print $1}')"
else
  echo "error: neither sha256sum nor shasum found in PATH" >&2
  exit 1
fi

if ! printf '%s' "$sha256" | grep -Eq '^[0-9a-f]{64}$'; then
  echo "error: unexpected SHA-256 output: ${sha256}" >&2
  exit 1
fi

out_file="${tmp_dir}/registry.yml.new"
awk -v tag="$tag" -v sha="$sha256" '
BEGIN {
  skip_next_sha = 0
  updated = 0
}
{
  if (skip_next_sha) {
    skip_next_sha = 0
    if ($0 ~ /^[[:space:]]*sha256:[[:space:]]*/) {
      next
    }
  }
  if ($0 ~ /^[[:space:]]*source:[[:space:]]*plat5dev\/templates\/\/[^@[:space:]]+(@[^[:space:]]+)?[[:space:]]*$/) {
    indent = $0
    sub(/source:.*/, "", indent)
    src = $0
    sub(/^[[:space:]]*source:[[:space:]]*/, "", src)
    sub(/@[^[:space:]]*$/, "", src)
    sub(/[[:space:]]*$/, "", src)
    print indent "source: " src "@" tag
    print indent "sha256: " sha
    skip_next_sha = 1
    updated++
    next
  }
  print
}
END {
  if (updated == 0) {
    print "error: no plat5dev/templates entries found in " FILENAME > "/dev/stderr"
    exit 1
  }
}
' "$registry_file" > "$out_file"

mv "$out_file" "$registry_file"
echo "Pinned plat5dev/templates entries in ${registry_file} to @${tag} (sha256: ${sha256})."
