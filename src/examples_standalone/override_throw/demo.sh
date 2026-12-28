#!/bin/bash -eu
set -o pipefail

# Run the program with and without the library that overrides __cxa_throw.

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
  run          run the program plainly
  run_linked   run the program that was linked with the library
  run_preload  run the plain program with the library preloaded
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
		"${bin}/main.elf"
		;;
	run_linked)
		need_built
		LD_LIBRARY_PATH="${lib}" "${bin}/main_linked.elf"
		;;
	run_preload)
		need_built
		LD_PRELOAD="${lib}/libthrow.so" "${bin}/main.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
