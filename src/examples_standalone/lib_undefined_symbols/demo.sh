#!/bin/bash -eu
set -o pipefail

# Link libraries that leave symbols undefined and see what the linker says.
#
# rsconstruct does not build this demo, whose point is what the link says, so
# the operations build it themselves, in a temporary directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  link                  link the libraries, then the program with no library, and see the error
  show_results          link the libraries and show what they depend on (ldd)
  show_results_verbose  link the libraries and show the versions they need and their unused dependencies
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

# compile everything and link the three libraries, none of which is told
# what it depends on
build() {
	cd "${here}"
	local flags=(-O2 -fpic -Wall -Werror -I../../include -I.)
	local name
	for name in add sub mis main
	do
		gcc "${flags[@]}" -c -o "${work}/${name}.o" "${name}.c"
	done
	for name in sub add mis
	do
		gcc -shared -o "${work}/lib${name}.so" "${work}/${name}.o"
	done
}

case "${operation}" in
	link)
		build
		echo "the three libraries linked, undefined symbols and all"
		if gcc -o "${work}/main.elf" "${work}/main.o"
		then
			echo "the program linked"
		else
			echo "as expected: the program does not link, nothing it was given defines its symbols"
		fi
		;;
	show_results)
		build
		ldd "${work}/libadd.so" "${work}/libsub.so" "${work}/libmis.so"
		;;
	show_results_verbose)
		build
		ldd -v "${work}/libadd.so" "${work}/libsub.so" "${work}/libmis.so"
		# ldd -u exits 1 when it finds a dependency that is not used
		ldd -u "${work}/libadd.so" "${work}/libsub.so" "${work}/libmis.so" || true
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
