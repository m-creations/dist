<!--
SPDX-FileCopyrightText: © 2026 m-creations GmbH
SPDX-License-Identifier: MIT
-->

# The Quicklisp dist m-creations

A [Quicklisp](https://www.quicklisp.org/) dist of the open-source Common
Lisp libraries of m-creations GmbH, served from
`http://ql.m-creations.net` (and the same paths over https for qlot).

```lisp
(ql-dist:install-dist "http://ql.m-creations.net/m-creations.txt" :prompt nil)
```

With qlot, in a `qlfile`:

```
dist m-creations https://ql.m-creations.net/m-creations.txt
```

## Build and Publishing

- `projects.txt` lists the projects and their git repositories.
- `.github/workflows/dist.yml` compiles a new version with
  [redist](https://codeberg.org/shirakumo/redist) (`build.sh`) when a
  project changed. The archives of a version become assets of a GitHub
  release of this repository, the index goes to the branch `gh-pages`,
  the state of redist (`distinfo.sexp`, `distinfo/`) to `main`.
  Archives once published never change; `build.sh` fails if one would.
- The server `ql.m-creations.net` runs `pull.sh` from a timer: it
  downloads the new archives, then updates its checkout of `gh-pages`.

The workflow runs redist from its source (`redist.sh`), at a pinned
commit of a fork whose archives are reproducible, with SBCL and a
fixed version of the Quicklisp dist, so that the libraries redist
packs with do not change between runs.

## Licence

MIT; see `LICENSES/MIT.txt`.
