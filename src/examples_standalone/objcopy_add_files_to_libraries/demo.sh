#!/bin/bash -eu
set -o pipefail

# Add a file as a new section of an existing shared library with objcopy(1).
#
# The build is a recipe (objcopy copies a system library and adds a section
# to the copy), so the operations run it themselves, in a temporary directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  strings  add extra.o to a copy of libmpi and find its text in the copy
  ldd      show what the original libmpi depends on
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

library=/usr/lib/x86_64-linux-gnu/libmpi.so.40

case "${operation}" in
	strings)
		cd "${here}"
		g++ -O2 -c -o "${work}/extra.o" extra.cc -I../../include
		objcopy --add-section "foobar=${work}/extra.o" "${library}" "${work}/libmpi.so"
		strings -a "${work}/libmpi.so" | grep "this is the content"
		;;
	ldd)
		ldd "${library}"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
