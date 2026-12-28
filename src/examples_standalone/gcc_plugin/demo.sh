#!/bin/bash -eu
set -o pipefail

# Build a gcc plugin and compile a program with it.
#
# The plugin must be built against the headers of the very gcc that loads it,
# so rsconstruct does not build it: the operation compiles into a temporary
# directory itself.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  build  build plugin.so, then compile main.c with -fplugin
EOF
}

if [[ "$#" -eq 0 ]]
then
	usage
	exit 1
fi
operation="$1"
shift

work=$(mktemp -d)
trap 'rm -rf "${work}"' EXIT

case "${operation}" in
	build)
		cd "${here}"
		ver=$(gcc -dumpversion)
		plugins=$(gcc -print-file-name=plugin)
		g++ -shared "-I${plugins}/include" -I../../include -O2 -Wall -Werror -fPIC -fno-rtti "-DVER=\"${ver}\"" plugin.c -o "${work}/plugin.so" -laspell
		gcc -I../../include "-fplugin=${work}/plugin.so" main.c -o "${work}/main.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
