#!/bin/bash -eu
set -o pipefail

# Show that the printf(3) of hello.c was compiled into a call to puts(3).

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  analyze  list the undefined symbols of the program that mention puts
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
	analyze)
		need_built
		nm --dynamic --undefined-only --without-symbol-versions "${bin}/hello.elf" | grep puts
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
