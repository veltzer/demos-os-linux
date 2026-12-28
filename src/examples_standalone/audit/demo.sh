#!/bin/bash -eu
set -o pipefail

# Run the program with and without the rtld-audit library.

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
  show_results       show what the library and the program depend on (ldd)
  run_without_audit  run the program plainly
  run_with_audit     run the program with LD_AUDIT naming the library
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
	show_results)
		need_built
		ldd "${lib}/libmyaudit.so" "${bin}/app.elf"
		ldd -v "${lib}/libmyaudit.so"
		# ldd -u exits 1 when it finds a dependency that is not used
		ldd -u "${lib}/libmyaudit.so" || true
		;;
	run_without_audit)
		need_built
		"${bin}/app.elf"
		;;
	run_with_audit)
		need_built
		LD_AUDIT="${lib}/libmyaudit.so" "${bin}/app.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
