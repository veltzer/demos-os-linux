#!/bin/bash -eu
set -o pipefail

# Show that gcc unlinks its output file before writing it.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  show  compile onto a hard link and see that the other name keeps the old content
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
	show)
		cd "${here}"
		flags=(-I../../include -O2 -Wall -Werror)
		g++ -c "${flags[@]}" -o "${work}/main1.o" main1.cc
		ln "${work}/main1.o" "${work}/main2.o"
		echo "before the second compile..."
		ls -l "${work}"/*.o
		strace -f -o "${work}/log.out" g++ -c "${flags[@]}" -o "${work}/main2.o" main2.cc
		echo "after the second compile..."
		ls -l "${work}"/*.o
		echo "here is an strace on what the compiler did..."
		grep main2.o "${work}/log.out" | tail -n 2
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
