#!/bin/bash -eu
set -o pipefail

# Compile with and without a precompiled header.
#
# The build is a recipe (the header is compiled first, into a directory that
# holds nothing else), so the operations run it themselves, in a temporary
# directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  build  precompile the header, then compile once with it and once without
  time   time ten compiles without the precompiled header and ten with it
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

flags=(-Winvalid-pch)

# compile main.cc $1 times, searching the directory $2 for myace.hh
compile() {
	local count="$1"
	local include="$2"
	local i
	for ((i = 0; i < count; i++))
	do
		g++ "-I${include}" "${flags[@]}" -c -o "${work}/main${i}.o" "${here}/main.cc"
	done
}

# pch/ holds only myace.hh.gch, so a compile that searches it must use it
precompile() {
	mkdir -p "${work}/pch"
	g++ "-I${here}/include" "${flags[@]}" -o "${work}/pch/myace.hh.gch" "${here}/include/myace.hh"
}

case "${operation}" in
	build)
		precompile
		compile 1 "${work}/pch"
		compile 1 "${here}/include"
		;;
	time)
		echo "without the precompiled header"
		time compile 10 "${here}/include"
		precompile
		echo "with the precompiled header"
		time compile 10 "${work}/pch"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
