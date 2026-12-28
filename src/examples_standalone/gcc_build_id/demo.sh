#!/bin/bash -eu
set -o pipefail

# Show the build id that the linker stored in the program.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  show  show the build id with file(1), nm(1) and readelf(1)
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
		file "${bin}/main.elf"
		# grep exits 1 when nm lists no such symbol, which is not an error here
		nm -a "${bin}/main.elf" | grep build-id || true
		readelf -x .note.gnu.build-id "${bin}/main.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
