#!/bin/bash -eu
set -o pipefail

# Find the leak of the program with valgrind(1).

here=$(dirname "${BASH_SOURCE[0]}")
here=$(cd "${here}" && pwd)
root=${here%/src/*}
out="${root}/out/processor.mass_generator.generic.cc${here#"${root}"}"
bin="${out}/bin"

usage() {
	cat <<EOF
usage: demo.sh <operation>

operations:
  check_opt         run the optimized program under valgrind
  checkverbose_opt  the same, with valgrind being verbose
  checkfull_opt     the same, with every leak in full
  check_dbg         run the debug program under valgrind
  checkverbose_dbg  the same, with valgrind being verbose
  checkfull_dbg     the same, with every leak in full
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
	check_opt)
		need_built
		valgrind --tool=memcheck "${bin}/main.opt.elf"
		;;
	checkverbose_opt)
		need_built
		valgrind -v --tool=memcheck "${bin}/main.opt.elf"
		;;
	checkfull_opt)
		need_built
		valgrind --leak-check=full --tool=memcheck "${bin}/main.opt.elf"
		;;
	check_dbg)
		need_built
		valgrind --tool=memcheck "${bin}/main.dbg.elf"
		;;
	checkverbose_dbg)
		need_built
		valgrind -v --tool=memcheck "${bin}/main.dbg.elf"
		;;
	checkfull_dbg)
		need_built
		valgrind --leak-check=full --tool=memcheck "${bin}/main.dbg.elf"
		;;
	*)
		echo "demo.sh: unknown operation: ${operation}" >&2
		usage >&2
		exit 1
		;;
esac
