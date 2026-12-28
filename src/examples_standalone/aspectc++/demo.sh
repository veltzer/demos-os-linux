#!/bin/bash -eu
set -o pipefail

# Build and run the AspectC++ hello world.
#
# This needs ag++, which rsconstruct does not build with, so the operation
# compiles into a temporary directory itself.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run  weave and compile with ag++, then run the program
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
	run)
		cd "${here}"
		ag++ -Wall -Werror -O3 -c -o "${work}/main.o" main.cc
		g++ -Wall -Werror -O3 -o "${work}/hello.elf" "${work}/main.o"
		"${work}/hello.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
