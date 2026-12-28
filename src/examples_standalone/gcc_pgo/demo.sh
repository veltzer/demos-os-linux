#!/bin/bash -eu
set -o pipefail

# Profile guided optimization with gcc.
#
# The build is a recipe (compile, run to collect a profile, compile again
# with the profile), so the operation runs it itself, in a temporary directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  build  build with -fprofile-generate, run, rebuild with -fprofile-use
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
		flags=(-I../../include -O2 -Wall -Werror)
		g++ "${flags[@]}" -fprofile-generate -c -o "${work}/main.o" main.cc
		g++ -fprofile-generate -o "${work}/main_phase1.elf" "${work}/main.o"
		# the run leaves main.gcda beside main.o
		"${work}/main_phase1.elf" > /dev/null
		cp "${work}/main.gcda" "${work}/main_phase2.gcda"
		g++ "${flags[@]}" -fprofile-use -c -o "${work}/main_phase2.o" main.cc
		g++ -o "${work}/main_phase2.elf" "${work}/main_phase2.o"
		ls -l "${work}"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
