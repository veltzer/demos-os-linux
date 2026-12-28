#!/bin/bash -eu
set -o pipefail

# Run one program under two names and see it behave differently.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  run  run the program through a link named hello and one named goodbye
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
	run)
		need_built
		# the program compares its argv[0] with ./hello.out and ./goodbye.out
		cd "${work}"
		ln -s "${bin}/hello_or_goodbye.elf" hello.out
		ln -s "${bin}/hello_or_goodbye.elf" goodbye.out
		./hello.out
		./goodbye.out
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
