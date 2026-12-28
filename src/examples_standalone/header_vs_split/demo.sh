#!/bin/bash -eu
set -o pipefail

# Run the header only and the split version, and compare their symbols.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"
obj="${out}/obj"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run   run both programs
  show  list the Counter symbols of every object file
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
		"${bin}/header_only.elf"
		"${bin}/split.elf"
		;;
	show)
		need_built
		objects=$(find "${obj}" -name '*.o' | sort)
		while IFS= read -r object
		do
			echo "${object#"${obj}/"}"
			# grep exits 1 for an object with no such symbol, which is not an error here
			nm -C "${object}" | grep Counter || true
		done <<<"${objects}"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
