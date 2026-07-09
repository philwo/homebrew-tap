#!/bin/bash
# Publish a package's source as a GitHub release asset and update its formula.
#
# Usage: bin/release.sh <name> <version>
#
# It tars packages/<name>, uploads it to a release tagged <name>-<version> in
# philwo/homebrew-tap, and rewrites Formula/<name>.rb with the new url, version,
# and sha256. After it runs, commit the formula change and push.

set -euo pipefail

if [[ $# -ne 2 ]]; then
	echo "Usage: $0 <name> <version>" >&2
	exit 1
fi

name="$1"
version="$2"
REPO="philwo/homebrew-tap"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="${REPO_ROOT}/packages/${name}"
if [[ ! -d "${src}" ]]; then
	echo "No source directory: ${src}" >&2
	exit 1
fi

DIST="${REPO_ROOT}/dist"
mkdir -p "${DIST}"
tag="${name}-${version}"
tarball="${DIST}/${tag}.tar.gz"

# Build the source tarball. The single top-level "<name>/" dir is what Homebrew
# strips when it unpacks, so `bin.install "..."` in the formula sees the files.
tar --numeric-owner --owner=0 --group=0 -czf "${tarball}" -C "${REPO_ROOT}/packages" "${name}"
sha="$(sha256sum "${tarball}" | cut -d' ' -f1)"

# Create the release on first use, then upload (clobbering an existing asset).
if ! gh release view "${tag}" -R "${REPO}" >/dev/null 2>&1; then
	echo ">> Creating release ${tag}"
	gh release create "${tag}" -R "${REPO}" \
		--title "${tag}" \
		--notes "Source tarball for ${name} ${version}." \
		--latest=false
fi
echo ">> Uploading ${tarball##*/}"
gh release upload "${tag}" -R "${REPO}" --clobber "${tarball}"

url="https://github.com/${REPO}/releases/download/${tag}/${tag}.tar.gz"
formula="${REPO_ROOT}/Formula/${name}.rb"
if [[ -f "${formula}" ]]; then
	sed -i -E \
		-e "s#^([[:space:]]*url ).*#\1\"${url}\"#" \
		-e "s#^([[:space:]]*version ).*#\1\"${version}\"#" \
		-e "s#^([[:space:]]*sha256 ).*#\1\"${sha}\"#" \
		"${formula}"
	echo ">> Updated ${formula#"${REPO_ROOT}/"}"
fi

echo ">> Done. ${tag} sha256=${sha}"
echo ">> Next: git add Formula/${name}.rb && git commit && git push"
