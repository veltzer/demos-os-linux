#!/bin/bash -eu
set -o pipefail

# Profile guided optimization with the Intel compiler.
#
# This needs the Intel compiler, which rsconstruct does not build with, so the
# operations compile into a temporary directory themselves.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  build  build with -prof-gen, run, rebuild with -prof-use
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
		cp "${here}/main.cc" "${work}"
		cd "${work}"
		flags=(-Wall -Werror -O2 "-I${here}/../../include")
		icc "${flags[@]}" -prof-gen -c -o main_stage1.o main.cc
		icc -o main_stage1.elf main_stage1.o
		./main_stage1.elf > /dev/null
		icc "${flags[@]}" -prof-use -c -o main_stage2.o main.cc
		icc -o main_stage2.elf main_stage2.o
		ls -l
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
