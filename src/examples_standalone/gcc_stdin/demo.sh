#!/bin/bash -eu
set -o pipefail

# Compile a program that gcc reads from its standard input.
#
# The build is a recipe (the source is piped into the compiler), so the
# operation runs it itself, in a temporary directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run  pipe my_include.hh and main.cc into g++ -x c++ -, then run the program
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
		cat my_include.hh main.cc | g++ -I../../include -O2 -Wall -Werror -o "${work}/main.elf" -x c++ -
		"${work}/main.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
