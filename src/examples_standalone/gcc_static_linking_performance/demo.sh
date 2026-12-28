#!/bin/bash -eu
set -o pipefail

# Time a billion calls into a static and into a dynamic library.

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
  time  time the dynamically and the statically linked program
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
	time)
		need_built
		echo "measuring dynamic"
		LD_LIBRARY_PATH="${lib}" bash -c 'time -p "$1"' time "${bin}/dynamic.elf"
		echo "measuring static"
		bash -c 'time -p "$1"' time "${bin}/static.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
