# The big `W` of `nm`

This example shows the two common ways in which a weak symbol (a `W` in the
output of `nm`) gets into an object file:

* a method defined inside a class body in a header file (here the constructor of `A`).
  Every compilation unit that uses the method emits its own copy, and the
  copies are weak so that the linker keeps one instead of failing on a
  multiple definition.
* a function explicitly marked with `__attribute__((weak))` (here `add`).

The example is compiled without optimization on purpose: with `-O2` the
constructor is inlined into `main` and is not emitted at all.

Do `./demo.sh show` to see the weak symbols.
