#!/bin/bash -eu

# Load, unload and inspect the kernel modules of this repository.
#
#	scripts/kmod.sh insmod src/kernel_standalone/hello
#	scripts/kmod.sh insmod src/kernel_standalone/myparam myparam=7
#	scripts/kmod.sh rmmod src/kernel_standalone/hello
#	scripts/kmod.sh modinfo src/kernel mod_list_mod
#	scripts/kmod.sh dmesg
#
# A module directory is one holding a linux-module.yaml. rsconstruct builds
# its modules into out/ and leaves no .ko beside the sources, so this script
# is what knows where the .ko of a directory is. Build first: rsconstruct build.
#
# A directory that builds one module needs no module name. One that builds
# several (src/kernel, src/kernel_standalone/multimod) takes the name right
# after the directory. Whatever follows is handed to insmod as module
# parameters.

out_dir="out/processor.mass_generator.generic.linux_module"
manifest_name="linux-module.yaml"

usage() {
	cat <<EOF
usage: scripts/kmod.sh <operation> [<module directory> [<module name>] [<parameter>...]]

operations:
  insmod   load the module of a directory into the running kernel
  rmmod    unload the module of a directory from the running kernel
  modinfo  show the description, parameters and dependencies of the module
  dmesg    show the last lines of the kernel log
EOF
}

fail() {
	echo "kmod.sh: $1" >&2
	exit 1
}

# set $module and $ko from "<module directory> [<module name>]" and leave the
# number of arguments consumed in $consumed
resolve() {
	local operation="$1"
	shift
	if [[ "$#" -eq 0 ]]
	then
		fail "${operation} needs a module directory, for example: scripts/kmod.sh ${operation} src/kernel_standalone/hello"
	fi
	local directory="${1%/}"
	local manifest="${directory}/${manifest_name}"
	if [[ ! -f "${manifest}" ]]
	then
		fail "${directory} is not a module directory (no ${manifest_name} in it)"
	fi
	local listing
	listing=$(sed -n 's/^[[:space:]]*-[[:space:]]*name:[[:space:]]*//p' "${manifest}")
	if [[ -z "${listing}" ]]
	then
		fail "${manifest} names no modules"
	fi
	local names
	mapfile -t names <<<"${listing}"
	consumed=1
	if [[ "${#names[@]}" -eq 1 ]]
	then
		module="${names[0]}"
	else
		if [[ "$#" -lt 2 ]]
		then
			echo "kmod.sh: ${directory} builds several modules, name one of them after the directory:" >&2
			printf '  %s\n' "${names[@]}" >&2
			exit 1
		fi
		module=""
		local name
		for name in "${names[@]}"
		do
			if [[ "${name}" = "$2" ]]
			then
				module="${name}"
			fi
		done
		if [[ -z "${module}" ]]
		then
			echo "kmod.sh: ${directory} builds no module named $2, it builds:" >&2
			printf '  %s\n' "${names[@]}" >&2
			exit 1
		fi
		consumed=2
	fi
	ko="${out_dir}/${directory}/${module}.ko"
}

# the built .ko must exist for the operations that read it
need_ko() {
	if [[ ! -f "${ko}" ]]
	then
		fail "${ko} is not built, run: rsconstruct build"
	fi
}

if [[ "$#" -eq 0 ]]
then
	usage
	exit 1
fi

operation="$1"
shift
# every path below is relative to the root of the repository
cd "$(dirname "${BASH_SOURCE[0]}")/.."

module=""
ko=""
consumed=0
case "${operation}" in
	insmod)
		resolve "${operation}" "$@"
		shift "${consumed}"
		need_ko
		sudo insmod "${ko}" "$@"
		;;
	rmmod)
		resolve "${operation}" "$@"
		sudo rmmod "${module}"
		;;
	modinfo)
		resolve "${operation}" "$@"
		need_ko
		modinfo "${ko}"
		;;
	dmesg)
		log=$(sudo dmesg)
		tail -10 <<<"${log}"
		;;
	*)
		echo "kmod.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
