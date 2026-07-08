#!/bin/bash
# Scaffold a new formula from the hello-philwo example.
#
# Usage: bin/new-formula.sh <name>
#
# Creates Formula/<name>.rb with the class name derived from <name>
# (e.g. my-tool -> class MyTool). Edit the new file to point at your source.

set -euo pipefail

if [[ $# -ne 1 ]]; then
	echo "Usage: $0 <name>" >&2
	exit 1
fi

name="$1"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
template="${REPO_ROOT}/Formula/hello-philwo.rb"
dest="${REPO_ROOT}/Formula/${name}.rb"

if [[ -e "${dest}" ]]; then
	echo "Formula already exists: ${dest}" >&2
	exit 1
fi

# Convert a-hyphenated-name to CamelCase for the Ruby class name.
class_name=""
IFS='-' read -ra parts <<< "${name}"
for p in "${parts[@]}"; do
	class_name+="${p^}"
done

sed \
	-e "s/class HelloPhilwo/class ${class_name}/" \
	-e "s/hello-philwo/${name}/g" \
	"${template}" > "${dest}"

echo "Created ${dest} (class ${class_name})."
echo "Edit it, then: git add Formula/${name}.rb && git commit && git push"
