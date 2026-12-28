#!/bin/bash -eu
set -o pipefail

# Ask gcc which optimizations each -O level turns on, and which warnings it has.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  count       count the optimizations each -O level enables
  optimizers  list the optimizations of one level: demo.sh optimizers 2 (or fast, s, g)
  warnings    list the warnings gcc supports and whether each is enabled
EOF
}

if [[ "$#" -eq 0 ]]
then
	usage
	exit 1
fi
operation="$1"
shift

case "${operation}" in
	count)
		for level in 0 1 2 3 4 "" fast s g
		do
			# grep -c exits 1 when it counts 0, which is an answer and not an error
			count=$(gcc -Q "-O${level}" --help=optimizers | grep -c enabled || true)
			echo "-O${level}: ${count}"
		done
		;;
	optimizers)
		if [[ "$#" -ne 1 ]]
		then
			echo "demo.sh: optimizers needs a level: 0, 1, 2, 3, 4, fast, s or g" >&2
			exit 1
		fi
		gcc -Q "-O$1" --help=optimizers
		;;
	warnings)
		gcc -Q --help=warnings
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
