#!/bin/bash -eu
set -o pipefail

# Show the macros that the preprocessor defines before reading any source.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  c   show the predefined macros of gcc
  cc  show the predefined macros of g++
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
	c)
		gcc -E -dM - < /dev/null
		;;
	cc)
		g++ -E -dM - < /dev/null
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
