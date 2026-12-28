#!/bin/bash -eu
set -o pipefail

# See which directories the compiler searches for #include <a.h>.
#
# cc.yaml builds the -I variant (main1). The -iquote variant does not compile,
# which is the point, so it is an operation here.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  iquote  compile with -iquote instead of -I and see <a.h> not found
  intel   compile with the Intel compiler, with -I and with -I-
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
	iquote)
		cd "${here}"
		if gcc -c main.c -iquote folder2 -iquote folder1 -o "${work}/main2.o"
		then
			echo "compiled"
		else
			echo "as expected: -iquote directories are searched only for #include \"a.h\""
		fi
		;;
	intel)
		cd "${here}"
		icpc -c main.c -Ifolder2 -Ifolder1 -o "${work}/main3.o"
		icpc -c main.c -I- -Ifolder2 -Ifolder1 -o "${work}/main4.o"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
