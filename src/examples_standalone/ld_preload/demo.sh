#!/bin/bash -eu
set -o pipefail

# Run the program with libraries preloaded in front of libm.
#
# Every run operation takes the number to pass to the program (default 0.5).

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
  run            run the program plainly
  run_ldprelib1  run it with liblib1.so preloaded
  run_ldprem     run it with our own libm.so preloaded
  run_ldlibpath  run it with LD_LIBRARY_PATH pointing at our libraries
  dis            disassemble the program with its source interleaved
EOF
}

if [[ "$#" -eq 0 ]]
then
	usage
	exit 1
fi
operation="$1"
shift

# an operation that uses what rsconstruct built says so first
need_built() {
	if [[ ! -d "${out}" ]]
	then
		echo "demo.sh: this demo is not built, run: rsconstruct build" >&2
		exit 1
	fi
}

case "${operation}" in
	run)
		need_built
		val="${1:-0.5}"
		"${bin}/main.elf" "${val}"
		;;
	run_ldprelib1)
		need_built
		val="${1:-0.5}"
		LD_PRELOAD="${lib}/liblib1.so" "${bin}/main.elf" "${val}"
		;;
	run_ldprem)
		need_built
		val="${1:-0.5}"
		LD_PRELOAD="${lib}/libm.so" "${bin}/main.elf" "${val}"
		;;
	run_ldlibpath)
		need_built
		val="${1:-0.5}"
		LD_LIBRARY_PATH="${lib}" "${bin}/main.elf" "${val}"
		;;
	dis)
		need_built
		objdump --source --disassemble "${bin}/main.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
