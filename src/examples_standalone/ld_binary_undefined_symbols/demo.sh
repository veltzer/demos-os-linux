#!/bin/bash -eu
set -o pipefail

# Run and inspect a program that was linked with undefined symbols.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run                   run the program
  show_results          show what the program depends on (ldd)
  show_results_verbose  show the versions the program needs and its unused dependencies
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
	show_results)
		need_built
		ldd "${bin}/main.elf"
		;;
	show_results_verbose)
		need_built
		ldd -v "${bin}/main.elf"
		# ldd -u exits 1 when it finds a dependency that is not used
		ldd -u "${bin}/main.elf" || true
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
