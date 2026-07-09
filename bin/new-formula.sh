#!/bin/bash
# Scaffold a new package from the hello-philwo example.
#
# Usage: bin/new-formula.sh <name>
#
# Creates:
#   Formula/<name>.rb        from the example, with the class name derived from
#                            <name> (e.g. my-tool -> class MyTool)
#   packages/<name>/<name>   a placeholder script to replace with your source
#
# Then edit both, and run bin/release.sh <name> <version> to publish and fill in
# the formula's url/version/sha256.

set -euo pipefail

if [[ $# -ne 1 ]]; then
	echo "Usage: $0 <name>" >&2
	exit 1
fi

name="$1"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
template="${REPO_ROOT}/Formula/hello-philwo.rb"
dest="${REPO_ROOT}/Formula/${name}.rb"
srcdir="${REPO_ROOT}/packages/${name}"

if [[ -e "${dest}" || -e "${srcdir}" ]]; then
	echo "Already exists: ${dest} or ${srcdir}" >&2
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

mkdir -p "${srcdir}"
cat > "${srcdir}/${name}" <<EOF
#!/bin/bash
echo "Hello from ${name}!"
EOF
chmod 755 "${srcdir}/${name}"

echo "Created ${dest} (class ${class_name})"
echo "Created ${srcdir}/${name}"
echo "Edit them, then: bin/release.sh ${name} <version>"
