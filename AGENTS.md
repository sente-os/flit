# AGENTS.md

Flit is in OCaml and C++: a web browser for Haiku, its interface on guitype
and its engine Ladybird's.

What it is to be, what is missing and its known faults are its PRD,
`prd/flit.md` in Sente's workbench. Read it before choosing what to do next or
changing how Flit looks.

## Commands

```sh
make setup    # once
make test
make lint
```

They run on any system. `FLIT_ENGINE` names the engine's folder where it is
not the installed one. What the engine and the pages said since Flit last
started is in `~/config/cache/Flit/engine.log`.

The engine is built on Linux, in a container; its output is kept in the Podman
volume `flit-engine`. `TARGET` is `airos-arm64` or `haiku-x86_64`, and
`SYSROOT` its `sysroot.tar`, as sente-os/packages makes it. A pull request
that changes the engine has CI build it for both systems, and keep it
in the release `engine`, where Flit's package takes it.

```sh
scripts/edit.sh open ladybird                             # into out/edit/ladybird
package/engine/enter.sh /flit/package/engine/deps.sh      # its dependencies
package/engine/enter.sh /flit/package/engine/build.sh     # the engine
scripts/edit.sh save ladybird                             # back into our patch
scripts/package.sh REVISION                               # Flit's package, to try
```

## Layout

```
bin/        the program
screens/    its window and its own pages
store/      what is kept: bookmarks, history, the tabs that were open
catalogue/  what is asked of Mozilla's catalogue of extensions, and its answers
engine/     the bridge, as OCaml sees it
bridge/     flit-bridge, in C++, built with the engine; its protocol is at the
            top of main.cpp
data/       the toolbar's icons
test/       tests; test_screens.mlx uses the window with no display;
            installed/ is Flit's as its package installs it, driven by
            `hey`: sente-os/packages runs it in a new Haiku and air/OS
            before a release, `make test` only builds it
package/    its package; ports/ladybird/ is the engine's release and our patch,
            engine/ what builds it
scripts/    the engine's source opened and saved, Flit packaged and tried
```

## Rules

- **Haiku on x86_64 and air/OS on arm64 alike**, as released: neither comes
  first, as Sente's AGENTS.md has it.
- **Only the bridge speaks Ladybird's protocol**, which is private and changes
  often. OCaml sees the bridge's own, which does not change with it.
- **The engine's patch stays small**: what Haiku needs and the build without
  `UI/`, each change where upstream would take it.
- **The interface is guitype's alone**, with no foreign toolkit shipped, linked
  or needed to build. What a page asks to be shown, a dialog, a menu or a list,
  the system shows; what is inside a page the engine draws.
- **What is kept is files any program can read**: a bookmark and a page visited
  are each an empty file with attributes, in `Bookmarks` and `History` in
  `~/config/settings/Flit`. There is no private link between Sente's apps.
- **What is said of a connection is what the engine vouches for, and no more**,
  and only of the page shown.
- **Flit is its own product**, as Ladybird's policy on its name asks
  (ladybird.org/trademark): it has a name and a logo of its own, and is never
  made to look official. That it is based on Ladybird is said at once, in the
  first sentence of the README and of its page on getsente.io, in those words,
  which the policy allows; About and the README's credits say whose Ladybird
  is.
- **H.264, H.265 and AAC are the system's**: the engine's own FFmpeg leaves
  them out, and it opens the system's `libavcodec` for them. Never bundle them.
