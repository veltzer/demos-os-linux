#!/bin/bash -eu
set -o pipefail

# Compile main.cc with the Intel compiler under several aliasing options.
#
# cc.yaml builds the two g++ variants (main6.elf and main7.elf).
# This needs the Intel compiler, which rsconstruct does not build with, so the
# operations compile into a temporary directory themselves.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  intel  compile the six icpc variants and show their sizes
  dis    compile the -O2 icpc variant and disassemble it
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
	intel)
		cd "${here}"
		flags=(-restrict -I../../include)
		icpc -O0 "${flags[@]}" -g3 main.cc -o "${work}/main0.elf"
		icpc -O2 "${flags[@]}" -g3 main.cc -o "${work}/main1.elf"
		icpc -O2 -no-simd "${flags[@]}" -g3 main.cc -o "${work}/main2.elf"
		icpc -O2 -fargument-noalias "${flags[@]}" -g3 main.cc -o "${work}/main3.elf"
		icpc -O2 -opt-multi-version-aggressive "${flags[@]}" -g3 main.cc -o "${work}/main4.elf"
		icpc -no-simd -fargument-alias -no-opt-multi-version-aggressive -no-ansi-alias "${flags[@]}" main.cc -o "${work}/main5.elf"
		ls -l "${work}"
		;;
	dis)
		cd "${here}"
		icpc -O2 -restrict -I../../include -g3 main.cc -o "${work}/main1.elf"
		objdump "${work}/main1.elf" --disassemble
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
