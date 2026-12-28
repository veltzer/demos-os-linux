#!/bin/bash -eu
set -o pipefail

# Format file.cc repeatedly with indent(1) and with uncrustify(1).

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  indent      format six times with indent and show what each pass changed
  uncrustify  format six times with uncrustify and show what each pass changed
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

# format file.cc, then the result, six times over, and show what each pass
# changed: a formatter that has settled changes nothing after the first pass
passes() {
	local name="$1"
	shift
	local previous="${here}/file.cc"
	local pass
	for pass in 1 2 3 4 5 6
	do
		"$@" "${previous}" "${work}/file.${name}.${pass}.out"
		echo "================ ${name} pass ${pass}"
		# diff exits 1 when the files differ, which is the answer and not an error
		diff "${previous}" "${work}/file.${name}.${pass}.out" || true
		previous="${work}/file.${name}.${pass}.out"
	done
}

run_indent() {
	indent "${indent_flags[@]}" "$1" -o "$2"
}

run_uncrustify() {
	uncrustify -q -c "${here}/uncrustify.cfg" -f "$1" -o "$2"
}

mapfile -t indent_flags < "${here}/indent.cfg"

case "${operation}" in
	indent)
		passes indent run_indent
		;;
	uncrustify)
		passes uncrustify run_uncrustify
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
