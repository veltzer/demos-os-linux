#!/bin/bash -eu
set -o pipefail

# Compile several source files with one Intel compiler command.
#
# This needs the Intel compiler, which rsconstruct does not build with, so the
# operations compile into a temporary directory themselves.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  build  compile f1.cc, f2.cc and f3.cc in one icpc command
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
		icpc -c "${here}/f1.cc" "${here}/f2.cc" "${here}/f3.cc"
		ls -l
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
