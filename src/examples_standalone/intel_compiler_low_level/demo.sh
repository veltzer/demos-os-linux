#!/bin/bash -eu
set -o pipefail

# Compile a program with the Intel compiler.
#
# This needs the Intel compiler, which rsconstruct does not build with, so the
# operations compile into a temporary directory themselves.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run  compile with icc and run the program
  dis  compile with icc and disassemble the program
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
		icc -Wall -Werror -I../../include main.c -o "${work}/main.elf"
		"${work}/main.elf"
		;;
	dis)
		cd "${here}"
		icc -Wall -Werror -I../../include main.c -o "${work}/main.elf"
		objdump "${work}/main.elf" --disassemble
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
