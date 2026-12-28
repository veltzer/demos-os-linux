#!/bin/bash -eu
set -o pipefail

# Run the program under gdb(1) with the commands of script.gdb.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  debug  run gdb in batch mode with script.gdb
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
	debug)
		need_built
		gdb "${bin}/main.elf" -batch -x "${here}/script.gdb"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
