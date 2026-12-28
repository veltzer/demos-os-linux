#!/bin/bash -eu
set -o pipefail

# Trace the library calls of the program with ltrace(1).

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"
lib="${out}/lib"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run              run the program with LD_LIBRARY_PATH pointing at the library
  trace            trace every library call of the program
  trace_only_func  trace only the calls to func
EOF
}

if [[ "$#" -eq 0 ]]
then
	usage
	exit 1
fi
operation="$1"
shift

if [[ ! -d "${out}" ]]
then
	echo "demo.sh: this demo is not built, run: rsconstruct build" >&2
	exit 1
fi

case "${operation}" in
	run)
		LD_LIBRARY_PATH="${lib}" "${bin}/main.elf"
		;;
	trace)
		LD_LIBRARY_PATH="${lib}" ltrace "${bin}/main.elf"
		;;
	trace_only_func)
		LD_LIBRARY_PATH="${lib}" ltrace -e func "${bin}/main.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
