# Header only versus split class

The same `Counter` class is written twice:

* `header_only`: every method is defined inside the class body, which makes
  the methods implicitly inline.
* `split`: the header only declares the class and `counter.cc` defines the methods.

Both programs print the same thing. The difference is in the object files:

* in `header_only` the compiler sees the bodies at every call and expands them in place,
  so `main.o` holds no `Counter` symbols at all.
* in `split` the compiler of `main.cc` sees only declarations, so `main.o`
  holds undefined (`U`) references to the methods, `counter.o` defines them (`T`),
  and the linker connects the two. No inlining across the two files happens
  (unless you ask for link time optimization).

Do `./demo.sh run` to run both and `./demo.sh show` to see the symbols.
