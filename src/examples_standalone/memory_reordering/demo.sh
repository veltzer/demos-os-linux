#!/bin/bash -eu
set -o pipefail

# Run the four memory reordering tests.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run  run each test with and without memory barriers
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
		echo "=== Dekker test: without barriers ==="
		"${bin}/main_no_barriers.elf" 500000
		echo "=== Dekker test: with barriers ==="
		"${bin}/main_with_barriers.elf" 500000
		echo "=== Flag+data test: without barriers ==="
		"${bin}/flag_data_no_barriers.elf" 500000
		echo "=== Flag+data test: with barriers ==="
		"${bin}/flag_data_with_barriers.elf" 500000
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
