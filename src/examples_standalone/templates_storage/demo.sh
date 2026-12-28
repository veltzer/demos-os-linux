#!/bin/bash -eu
set -o pipefail

# Show the symbols of the object that uses the template.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
obj="${out}/obj"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  dump  show the symbol table of use_a.o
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
	dump)
		need_built
		objdump --syms -C "${obj}/out.elf/use_a.o"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
