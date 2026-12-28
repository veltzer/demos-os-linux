#!/bin/bash -eu
set -o pipefail

# Move the debug info of a program out of its objects with objcopy(1).
#
# The other ways of making debug info smaller are plain compiler flags, and
# cc.yaml builds them. This one is a recipe, so the operation runs it itself,
# in a temporary directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  reduced  compile, split the debug info into .debug.o files, link what is left
  sizes    show the size of every variant that cc.yaml built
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
	reduced)
		cd "${here}"
		for name in main1 main2
		do
			g++ -ggdb3 -c -o "${work}/${name}.reduced.o" "${name}.cc"
			objcopy --only-keep-debug "${work}/${name}.reduced.o" "${work}/${name}.debug.o"
			objcopy --strip-debug "${work}/${name}.reduced.o" "${work}/${name}.reduced.o"
		done
		g++ -o "${work}/main.reduced.elf" "${work}/main1.reduced.o" "${work}/main2.reduced.o" -lACE -ldl -lrt
		ls -l "${work}"
		;;
	sizes)
		need_built
		ls -l "${bin}"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
