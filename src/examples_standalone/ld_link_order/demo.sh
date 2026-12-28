#!/bin/bash -eu
set -o pipefail

# Show what each library and program of this demo depends on, and run them.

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
  ldd              run ldd(1) on every library and every program
  run_main         run the program that links both liba and libb
  run_main_awithb  run the program that links only the liba that links libb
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
	ldd)
		need_built
		for file in "${lib}/liba.so" "${lib}/libb.so" "${lib}/libawithb.so" "${lib}/libawithbrpath.so" "${bin}/main.elf" "${bin}/main_awithb.elf" "${bin}/main_awithbrpath.elf"
		do
			echo "${file##*/}"
			ldd "${file}"
		done
		;;
	run_main)
		need_built
		LD_LIBRARY_PATH="${lib}" "${bin}/main.elf"
		;;
	run_main_awithb)
		need_built
		LD_LIBRARY_PATH="${lib}" "${bin}/main_awithb.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
