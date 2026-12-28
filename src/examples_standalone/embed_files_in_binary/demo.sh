#!/bin/bash -eu
set -o pipefail

# Embed data.txt in a program with objcopy(1).
#
# The build is a recipe (objcopy makes an object out of a text file), so the
# operation runs it itself, in a temporary directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run  turn data.txt into an object, link it into the program and run it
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
		# the symbols objcopy creates are named after the input path as given
		# (_binary_data_txt_start), which is why this runs beside data.txt
		objcopy --input-format binary --output-format elf64-x86-64 --binary-architecture i386 data.txt "${work}/data.o"
		g++ -I../../include -c -o "${work}/main.o" main.cc
		g++ -o "${work}/main.elf" "${work}/data.o" "${work}/main.o"
		"${work}/main.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
