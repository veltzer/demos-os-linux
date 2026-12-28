#!/bin/bash -eu
set -o pipefail

# Run the program, run the library itself, and inspect the library.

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
  run                   run the program with LD_LIBRARY_PATH pointing at the library
  run_library           run the library as if it were a program
  show_results          show what the library and the program depend on (ldd)
  show_results_verbose  show the versions the library needs and its unused dependencies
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
		LD_LIBRARY_PATH="${lib}" "${bin}/main.elf"
		;;
	run_library)
		need_built
		"${lib}/libadd.so"
		;;
	show_results)
		need_built
		ldd "${lib}/libadd.so"
		ldd "${bin}/main.elf"
		;;
	show_results_verbose)
		need_built
		ldd -v "${lib}/libadd.so"
		# ldd -u exits 1 when it finds a dependency that is not used
		ldd -u "${lib}/libadd.so" || true
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
