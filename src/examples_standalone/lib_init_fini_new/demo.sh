#!/bin/bash -eu
set -o pipefail

# Run the program and inspect libfoo.so.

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
  run           run the program with LD_LIBRARY_PATH pointing at the library
  dump          show the symbol table of libfoo.so
  dump_private  show the dynamic section of libfoo.so
  dump_all      show the content of every section of libfoo.so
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
	dump)
		need_built
		objdump -t "${lib}/libfoo.so"
		;;
	dump_private)
		need_built
		objdump -p "${lib}/libfoo.so"
		;;
	dump_all)
		need_built
		objdump -s "${lib}/libfoo.so"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
