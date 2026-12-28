#!/bin/bash -eu
set -o pipefail

# Compile with and without a precompiled header under the Intel compiler.
#
# This needs the Intel compiler, which rsconstruct does not build with, so the
# operations compile into a temporary directory themselves.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  test  create the precompiled header, then time a compile with it and without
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
	test)
		cd "${here}"
		flags=(-I/usr/include/x86_64-linux-gnu/c++/4.8 -I.)
		icpc "${flags[@]}" -pch-create "${work}/hello.pchi" hello.cc -o "${work}/a.out"
		echo "with the precompiled header"
		time icpc "${flags[@]}" -pch-use "${work}/hello.pchi" goodbye.cc -o "${work}/test_opt.out"
		echo "without the precompiled header"
		time icpc "${flags[@]}" goodbye.cc -o "${work}/test_noopt.out"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
