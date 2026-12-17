#!/bin/bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: © 2026 m-creations GmbH
#
# redist.sh ARGS...: runs redist from its source tree, with the SBCL and
# the Quicklisp at hand, as the redist executable would run.
#   REDIST_SOURCE    the source tree of redist
#   QUICKLISP_SETUP  default ~/quicklisp/setup.lisp
set -euo pipefail
src=$(cd "${REDIST_SOURCE:?source tree of redist}" && pwd)
# redist finds its templates next to the program it runs as (argv[0])
exec sbcl --noinform --no-userinit --non-interactive \
  --load "${QUICKLISP_SETUP:-$HOME/quicklisp/setup.lisp}" \
  --eval "(push #p\"$src/\" asdf:*central-registry*)" \
  --eval '(ql:quickload :redist/standalone :silent t)' \
  --eval "(setf (first sb-ext:*posix-argv*) \"$src/redist\")" \
  --eval '(org.shirakumo.redist::main (rest (member "--" sb-ext:*posix-argv* :test (function string=))))' \
  --quit --end-toplevel-options -- "$@"
