#!/bin/bash -eu
set -o pipefail

# Show the weak symbols (the compiler generated constructors) of every object.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
obj="${out}/obj"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  show  list the weak symbols of every object file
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
	show)
		need_built
		for object in "${obj}/main.elf"/*.o
		do
			echo "${object##*/}"
			# grep exits 1 for an object with no such symbol, which is not an error here
			nm -C "${object}" | grep W || true
		done
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
