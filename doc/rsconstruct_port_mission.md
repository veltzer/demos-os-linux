# Mission: port demos-os-linux from GNU Make to rsconstruct

## Status

**The port is finished and no makefile is left in this repository.**
`rsconstruct.toml` drives both CI (`.github/workflows/cicd.yml`) and the local
developer workflow.

- The top-level Makefile went in `ad252f1f` ("Remove the top-level Makefile;
  rsconstruct builds everything").
- The per-folder Makefiles of the standalone examples, exercises and kernel
  modules, and the `Makefile.mk` they included, went in December 2026. Each
  is now a `cc.yaml` or a `linux-module.yaml`, with a `demo.sh` beside it for
  what the Makefile did besides building.
- `scripts/wrapper_compile.py`, the compile wrapper of the Makefile build, is
  deleted.

This document is kept as the record of that port: what the Makefiles used to
do and what became of each thing. The few items that were dropped without a
replacement are listed at the end, in case one of them is missed.

## What builds what

| Capability                        | rsconstruct processor                                 |
| --------------------------------- | ----------------------------------------------------- |
| Compile one `.c`/`.cc` with GCC   | `processor.generator.cc_single_file.gcc`              |
| Compile one `.c`/`.cc` with Clang | `processor.generator.cc_single_file.clang`            |
| Libraries and multi-file programs | `processor.mass_generator.generic.cc` (`cc.yaml`)     |
| Kernel modules                    | `processor.mass_generator.generic.linux_module`       |
| Demos whose build is a recipe     | `processor.checker.script.demo_build` (`build.sh`)    |
| `cppcheck`                        | `processor.checker.cppcheck.programs`, `.standalone`  |
| `clang-tidy`                      | `processor.checker.clang_tidy`                        |
| `cpplint`                         | `processor.checker.icpplint`                          |
| License header of every source    | `processor.checker.license_header`                    |
| Markdown lint and spelling        | `processor.checker.rumdl`, `processor.checker.zspell` |
| `taplo`, `yamllint`               | `processor.checker.taplo`, `.iyamllint`               |
| Python lint and types             | `processor.checker.ruff`, `processor.checker.pyrefly` |
| `shellcheck`                      | `processor.checker.ishellcheck`                       |
| Whole-project sanity script       | `processor.checker.script.check_all` (disabled)       |
| OS packages                       | `[dependencies] system = [...]`                       |

## What became of each thing the Makefiles did

### 1. Per-folder Makefiles

- **Standalone examples and exercises.** Compiling and linking is described
  by a `cc.yaml` in the folder, which `scripts/cc_project.py` builds into
  `out/processor.mass_generator.generic.cc/`. The other targets a Makefile
  had (`run`, `show`, `debug`, `time`, ...) are the operations of a `demo.sh`
  in the same folder; run without arguments it lists them.
- **Recipe builds.** Ten demos build in a way a `cc.yaml` cannot describe
  (profile guided optimization, precompiled headers, `objcopy`, reproducible
  builds, ...). Their recipe is a `demo.sh` operation that works in a
  temporary directory, and a `build.sh` beside it runs that operation so the
  build still checks it.
- **Kernel modules.** `linux-module.yaml` names the modules of a folder and
  `scripts/linux_module.py` builds them through `kbuild`, writing the `Kbuild`
  file itself. The `insmod`, `rmmod`, `modinfo` and `dmesg` targets are
  `scripts/kmod.sh`, one script for every module folder.
- **The `make` example** that demonstrated make itself is gone: makefile
  examples belong to the demos-build-make repository.

### 2. The `wrapper_compile.py` shim

It wrapped every compile and link with optional ccache, timing and a debug
print, controlled by the `CCACHE` and `DO_MKDBG` flags. rsconstruct invokes
the compiler directly and caches products itself, so the wrapper is deleted
and ccache is not used. To see the commands of a build:
`rsconstruct --show-child-processes --show-output build`.

### 3. Markdown checks

Markdown is linted by `processor.checker.rumdl` (configured in `.rumdl.toml`)
and spell checked by `processor.checker.zspell`. The `mdl` rule, the bundled
`gems/` directory, `Gemfile`, `.mdlrc`/`.mdl.style.rb`, the `ruby` dependency
and the `aspell` rule are all gone.

### 4. Shell-script syntax check

`processor.checker.ishellcheck` runs `shellcheck` on every script under `src`,
`misc` and `scripts`, with the checks named in `.shellcheckrc`.

### 5. Pylint

Dropped. `ruff` and `pyrefly` check the Python scripts.

### 6. Build-flag switches and CI-aware behavior

The `DO_*` toggles at the top of the Makefile are gone. A processor is turned
off with `enabled = false` in its section, and CI runs the same
`rsconstruct build` as a developer does, except that it skips the kernel
modules (`-x processor.mass_generator.generic.linux_module`), which need the
headers of the running kernel.

### 7. `out/` directory layout

Make built into `out/` mirroring the source paths. rsconstruct builds into
`out/<processor>/<source path>`, and nothing is written beside the sources.

## Dropped without a replacement

These existed in the Makefiles and nothing does them today.

- **The `check_*` hygiene targets.** About 25 git-grep pipelines
  (`check_ws`, `check_main`, `check_include`, `check_exit`, ...).
  `scripts/check_all.py` implements them again, but
  `processor.checker.script.check_all` is `enabled = false`. The license
  check alone was ported, as `processor.checker.license_header`.
- **Disassembly and preprocessed output of every example** (`.dis` via
  `objdump --disassemble --source`, `.p` via `gcc -E`). A few standalone
  demos have a `dis` operation in their `demo.sh`; there is nothing for the
  single-file examples.
- **Debug and optimization variants of the whole tree** (`DEBUG`, `OPT`,
  `-std=`). They would need a second `cc_single_file` instance each.
- **Code-formatting targets** (`format_uncrustify`; `format_astyle` and
  `format_indent` were already disabled).
- **Kernel operator shortcuts** other than what `scripts/kmod.sh` does:
  `kernel_tail[f]`, `kernel_syslog_tail[f]`, `kernel_dmesg_clean`,
  `kernel_halt`, `kernel_reboot`, `kernel_makeeasy`, `modules_install`.
- **Source-tree introspection targets**: `sloccount`, `cloc`, `count_files`,
  `find_not_source`, `find_not_target`, `find_exercises`, `archive_src`,
  `archive_ace`, `git_maintain`, `todo`.
