#!/bin/bash -eu
set -o pipefail

# Compile several source files with one compiler command.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  build  compile file1.c, file2.c and file3.c in one g++ command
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
	build)
		cd "${work}"
		g++ -c "${here}/file1.c" "${here}/file2.c" "${here}/file3.c"
		ls -l
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
