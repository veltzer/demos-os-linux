#!/bin/bash -eu

# The build of this demo is a recipe and not a compile and link that cc.yaml
# can describe, so rsconstruct runs this script to check that the recipe
# still works. The recipe itself is in demo.sh.

here=$(dirname "${BASH_SOURCE[0]}")
"${here}/demo.sh" indent > /dev/null
"${here}/demo.sh" uncrustify > /dev/null
