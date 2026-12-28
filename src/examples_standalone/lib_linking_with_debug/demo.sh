#!/bin/bash -eu
set -o pipefail

# Check whether a library differs when linked against a debug or a release library.
#
# The build is a recipe (libadd.so is a symbolic link that is pointed at the
# debug and then at the release library), so the operation runs it itself, in
# a temporary directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  cmp  link libuse against the debug and the release libadd and compare the two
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
	cmp)
		cd "${here}"
		flags=(-fpic -Wall -Werror -I../../include)
		gcc "${flags[@]}" -g3 add.c -shared -o "${work}/libadd_debug.so"
		gcc "${flags[@]}" -O2 add.c -shared -o "${work}/libadd_release.so"
		for kind in debug release
		do
			ln -sf "libadd_${kind}.so" "${work}/libadd.so"
			gcc "${flags[@]}" use.c -shared -o "${work}/libuse_${kind}.so" "-L${work}" -ladd
		done
		cmp "${work}/libuse_debug.so" "${work}/libuse_release.so"
		echo "libuse_debug.so and libuse_release.so are the same"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
