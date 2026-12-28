#!/bin/bash -eu
set -o pipefail

# Check what makes two builds of the same source differ.
#
# The build is a recipe (the same source compiled several times and the
# results compared), so the operations run it themselves, in a temporary
# directory.

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  check  build twice, at two dates and in two directories, and compare
  diff   show the paths recorded in the debug info of the two directory builds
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

flags=("-I${here}/../../include" -O2 -g -Wall -Werror)

# expect same|differ FILE1 FILE2: say whether the two files are the same and
# fail if that is not what was expected
expect() {
	local got=differ
	if cmp -s "${work}/$2" "${work}/$3"
	then
		got=same
	fi
	echo "  $2 vs $3: ${got} (expected $1)"
	[[ "${got}" = "$1" ]]
}

# compile main.c from two directories, with and without -ffile-prefix-map
build_dirs() {
	local name
	for name in a b
	do
		mkdir "${work}/${name}"
		cp "${here}/main.c" "${work}/${name}"
		cd "${work}/${name}"
		gcc "${flags[@]}" -o "${work}/dir_${name}.elf" "${work}/${name}/main.c"
		gcc "${flags[@]}" "-ffile-prefix-map=${work}/${name}=." -o "${work}/dir_map_${name}.elf" "${work}/${name}/main.c"
	done
	cd "${here}"
}

case "${operation}" in
	check)
		cd "${here}"
		echo "check_twice"
		gcc "${flags[@]}" -o "${work}/twice1.elf" main.c
		gcc "${flags[@]}" -o "${work}/twice2.elf" main.c
		expect same twice1.elf twice2.elf
		echo "check_date"
		SOURCE_DATE_EPOCH=0 gcc "${flags[@]}" -o "${work}/date_epoch0.elf" stamp.c
		SOURCE_DATE_EPOCH=86400 gcc "${flags[@]}" -o "${work}/date_epoch1.elf" stamp.c
		SOURCE_DATE_EPOCH=0 gcc "${flags[@]}" -o "${work}/date_epoch0_again.elf" stamp.c
		expect differ date_epoch0.elf date_epoch1.elf
		expect same date_epoch0.elf date_epoch0_again.elf
		echo "check_dir"
		build_dirs
		expect differ dir_a.elf dir_b.elf
		expect same dir_map_a.elf dir_map_b.elf
		;;
	diff)
		build_dirs
		for name in a b
		do
			# grep -m2 stops reading early, which ends readelf with SIGPIPE
			readelf --debug-dump=info "${work}/dir_${name}.elf" | grep -m2 -E 'DW_AT_(name|comp_dir)' || true
		done
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
