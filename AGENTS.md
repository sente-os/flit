# AGENTS.md

Flit is in OCaml and C++: a web browser for Haiku and air/OS, its interface on
guitype and its engine Ladybird's.

## What it is made of

| Part | Whose | Kept here as |
|---|---|---|
| The browser: windows, tabs, the address, menus, history, bookmarks, downloads, settings | ours, in OCaml, on guitype | source |
| The bridge between it and the engine | ours, in C++ | source |
| The engine: Ladybird's processes, from `ladybird-hub` down | Ladybird's | an address, a SHA-256 and `haiku.patch` |

Ladybird's interface is a program of its own, which asks `ladybird-hub` for
everything over IPC (`Services/Hub/*.ipc`). Flit takes its place. That
protocol is private and changes often, so only the bridge speaks it, and OCaml
sees a small interface that does not change with it.

## Rules

- **No Qt**, nor any other foreign toolkit: not shipped, not linked, not
  needed to build. Ladybird's `UI/` is left out of the build whole.
- **The interface is guitype's alone**, Haiku's own controls. What it lacks,
  the live view of a page above all, is added there, together, in one release.
- **The system's way first**: its colours and fonts, its file panels and
  notifications, bookmarks as files, a download's type and address as its
  attributes, passwords in its key store, links to the program preferred.
- **What a page asks to be shown, the system shows**: dialogs, menus,
  drop-down lists, pickers. What is inside a page the engine draws.
- **Flit is its own product.** Ladybird's policy on its name asks so
  (ladybird.org/trademark): its name and logo are in About alone, with its
  copyright and licence, where Flit is said to be based on it. What sites are
  told of the engine is Ladybird's.
- **The patch stays small**: what Haiku needs and the build without `UI/`,
  each change where upstream would take it.
- **The engine is built on Linux**, in a container, as every Sente app is;
  nothing is compiled in the guest.
