#!/bin/bash -eu
set -o pipefail

# Show which object holds the instantiations of the template.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
obj="${out}/obj"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  nm  list the symbols of every object file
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
	nm)
		need_built
		for name in bar zoo ins
		do
			nm -C "${obj}/${name}/${name}.o"
		done
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
