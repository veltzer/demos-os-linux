#!/bin/bash -eu
set -o pipefail

# Debug the core of a stripped program with its unstripped twin.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  debug  crash the stripped program, then open its core with the unstripped one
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

work=$(mktemp -d)
trap 'rm -rf "${work}"' EXIT

case "${operation}" in
	debug)
		need_built
		cd "${work}"
		ulimit -c unlimited
		# the program crashes on purpose: the core it leaves is what gets debugged
		"${bin}/main.forclient.elf" || true
		gdb --core=core "${bin}/main.forhq.elf" -batch -ex list
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
