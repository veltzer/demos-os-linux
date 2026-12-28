#!/bin/bash -eu
set -o pipefail

# Compare the size of the debug info under the Intel compiler's debug options.
#
# This needs the Intel compiler, which rsconstruct does not build with, so the
# operations compile into a temporary directory themselves.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  build  compile the file under ten sets of debug options and show the sizes
EOF
}

if [[ "$#" -eq 0 ]]
then
	usage
	exit 1
fi
operation="$1"
shift

work=$(mktemp -d)
trap 'rm -rf "${work}"' EXIT

case "${operation}" in
	build)
		cd "${here}"
		flags=(-Wall -Werror -I../../include -I/usr/include/i386-linux-gnu/c++/4.8)
		variants=(
			""
			"-g"
			"-g2"
			"-g3"
			"-g -O2"
			"-O2 -g"
			"-debug none -O2"
			"-debug all -O2"
			"-debug minimal -O2"
			"-g -debug noinline-debug-info -O2"
		)
		for i in "${!variants[@]}"
		do
			read -r -a options <<<"${variants[i]}"
			icpc "${options[@]}" -c "${flags[@]}" big_debuginfo_file.cc -o "${work}/ver${i}.o"
		done
		ls -l "${work}"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
