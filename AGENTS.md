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

- **Plain Haiku is the main target, first of all**: the release people
  install, as it is, on x86_64. Flit works there with no help from air/OS or
  Sente OS: a fault of the system's that Flit runs into is got round in Flit,
  and mended in Sente OS besides.
- **No Qt**, nor any other foreign toolkit: not shipped, not linked, not
  needed to build. Ladybird's `UI/` is left out of the build whole.
- **The interface is guitype's alone**, Haiku's own controls. What it lacks,
  the live view of a page above all, is added there, together, in one release.
- **The system's way first**: its colours and fonts, its file panels and
  notifications, bookmarks as files, a download's type and address as its
  attributes, passwords in its key store, links to the program preferred.
- **What others can use is kept where they find it**: files with attributes and
  types, queries, and Haiku's own messages, never a private link between
  Sente's apps. So Tracker, WebPositive and any program see what Spotty sees.
- **What a page asks to be shown, the system shows**: dialogs, menus,
  drop-down lists, pickers. What is inside a page the engine draws.
- **As simple as Ladybird's own window, in Haiku's controls**: a row of tabs;
  under it back, forward, reload, the address, which also searches, a star
  for a bookmark and the button of the one menu; then the page, to the
  window's edges. There is no menu bar. A new tab is empty, with the address
  ready to type in. Anything more is in that menu, and the browser's own
  pages, Settings, History and Downloads, open in a tab.
- **The browser's own pages are one kind of page**, `screens/own_page.mlx`'s: a
  column in the middle of the panel's grey, no wider than is read with ease,
  the title on top and white cards under it, guitype's `Tile`s, as Games'
  repositories have: one for each section of Settings, each download and each
  day of History. A section's or a day's name is above its card. In one, what
  a row is stands at the left and its control at the right, with a line
  between rows, and buttons are a menu's height. Settings is such a page, not
  a window as Sente's other apps have, since a browser's is looked for in a
  tab.
- **Tabs and icons are Haiku's**: the system draws the tabs, as WebPositive's
  are, and the toolbar's icons are its own. Haiku has none to reload:
  `scripts/icons.py` draws that one, in its arrows' style.
- **One line down the left, one middle to a row**: a tab's icon,
  and the back arrow start at `Look.edge`, and a field keeps
  its own height in the middle of its row, never the row's.
- **Flit is its own product.** Ladybird's policy on its name asks so
  (ladybird.org/trademark): its name and logo are in About alone, with its
  copyright and licence, where Flit is said to be based on it. What sites are
  told of the engine is Ladybird's.
- **H.264, H.265 and AAC are the system's**: the engine's own FFmpeg leaves
  them out, and it opens the system's `libavcodec` for them, as on Linux, of
  major version 60 to 63. Without one, such a video does not play.
- **The patch stays small**: what Haiku needs and the build without `UI/`,
  each change where upstream would take it.
- **The engine is built on Linux**, in a container, as every Sente app is;
  nothing is compiled in the guest.

## Layout

```
bin/flit.ml              the program: the browser, on this computer
screens/                 the browser: browser.mlx its window, tab_bar.ml, icons.ml,
                         history_page.mlx, downloads_page.mlx, search.mlx,
                         settings.mlx, own_page.mlx what its own pages share;
                         test/test_screens.mlx uses it with no display
store/                   one search of it all, and what is kept: pages visited and bookmarks, files
                         with Haiku's attributes, and the tabs that were open
data/icons/              the toolbar's, written by scripts/icons.py
engine/                  the bridge as OCaml sees it
  protocol.ml              its lines, read and written; test/ holds it
bridge/                  the bridge: a program, flit-bridge, built with the engine
  main.cpp                 its protocol, a line for each thing, is at its top
  unheard.py               writes what ignores the messages it does not name
package/ports/ladybird/  the engine: its release, and our patch to it
package/engine/          what builds it on Linux, and its dependencies
  clang.cfg, once.cpp      how clang compiles and links for Haiku, and why
  haiku.cmake, triplets/   CMake's and vcpkg's target
  ports/                   our patches to vcpkg's ports
  aarch64-unknown-haiku.json  Rust's target: upstream has Haiku on Intel alone
  fonts.conf               Haiku's font folders, for the engine alone
scripts/edit.sh          opens the engine's source to work on, and saves it
scripts/try.sh           puts the engine in the guest, and shoots a page with it
scripts/package.sh       makes Flit's package in the guest, the engine in it
scripts/icon.py          draws Flit's icon, package/Icon.rdef
```

## Commands

```sh
make setup                  # once
make test
make lint
```

`FLIT_ENGINE` names the engine's folder, with `icons/` in it, where it is not
the installed one.

## Building the engine

```sh
scripts/edit.sh open ladybird                             # into out/edit/ladybird
package/engine/enter.sh /flit/package/engine/deps.sh      # its dependencies
package/engine/enter.sh /flit/package/engine/build.sh     # the engine
scripts/edit.sh save ladybird                             # back into our patch
```

`SYSROOT` is air/OS's `sysroot.tar`, as sente-os/packages makes it. The
dependencies are vcpkg's, at the versions and with the patches Ladybird pins.
All of it is kept in the Podman volume `flit-engine`.

## What is kept

A bookmark and a page visited are each an empty file, what it says its
attributes, as Cally's events and People's people are: `META:url`,
`META:title`, and for a page `Visit:Last` and `Visit:Count`. They are in
`Bookmarks` and `History` in `~/config/settings/Flit`, named for their titles,
so Tracker shows and deletes them and any query finds them, Spotty's among
them, by two indexes every Haiku disk has: the name's and the address's. The
bookmark's type is Haiku's own, the page's is `application/x-vnd.sente-visited-page`.

- A page has one file, whatever its visits: one for each would be ten times the
  files for a list nobody reads. So History shows a page under its last day.
- The five thousand last visited are kept: 2 KB each, 10 MB, made in under 3 s
  and read at each start. A database of our own would hold more and be seen by
  Flit alone.
- Settings can stop pages being kept. What was kept before stays until it is
  cleared.

**What another program opens** comes as an address or a file to the Flit that
runs, and goes to the tab that has it, the one shown if it is empty, or a new
one. A bookmark or a page visited opens the address it keeps. Flit opens other
programs' links once Settings is told to: never by itself. Haiku's `urlwrapper`
then sends it every bookmark too.

## Settings

What the person chooses is Flit's, in `~/config/settings/Flit/settings`, and
told to the engine each time it starts. What to block is EasyList's and
EasyPrivacy's lists, which the engine fetches once blocking is turned on, and
again when they are a day old.

## When a page goes wrong

`~/config/cache/Flit/engine.log` holds what the engine and the pages said since
Flit was last started, a page's errors in JavaScript among it.

## Known faults

- **Closing Flit can lock up the system's shared memory.** Stopped with
  YouTube open, in the guest, `ladybird-hub` stayed in the kernel, not even
  `kill -9` ended it, and no engine started, nor did `df` answer, until a
  restart. The engine's shared memory is `shm_open`'s, on the ramfs at
  `/var/shared_memory`, where it is believed to be stuck; the cause is not
  found. It is to be reproduced in a guest of its own, never the one in use.
- **The desktop froze once as Flit was ended**: in the test guest, on
  19 December 2026, with Flit and air/OS's own browser both ended by `kill`.
  app_server ran on and no program could open a window until a restart. It is
  not known which of the two did it, or whether it is the fault above.
- **WebAssembly needs an ARM processor of version 8.1**: the engine's code for
  it is written with that version's instructions. On an older one, such as
  the Raspberry Pi 4's, a page that uses WebAssembly is expected to crash,
  where it should be told there is none. Haiku does not say what an ARM
  processor has, so the engine tries an instruction of each kind.
- **An engine that never answers is waited for in silence**: the window says
  nothing.

## Not now

- **A sandbox, and a switch for the JITs.** On Haiku every program has all of
  the user's rights, and the user is root, so neither would hold much back
  there. Ladybird has no sandbox for Haiku: a page that takes over the
  renderer can do all that the user can.

## Complete

Flit is released as a complete browser or not at all: what follows is work to
be done, not limits to be listed. It is finished when each works in the guest.

**The measure is a day's use as one's only browser**: to watch a video, full
screen and with its sound, to read and write mail in Gmail, and to hold a video
call in Google Meet. The work goes in that order: video, sound and full
screen; the menu and the bookmarks; Gmail; Meet, which needs video calls, a
microphone and a camera; then the rest.

**The one menu is Ladybird's, in its order**: New tab, New window, New private
window, Reopen closed tab; History, Bookmarks, Downloads, Extensions; Zoom,
Find in page; Settings, Inspect, Help. An item is in it once it works. A button
beside it opens one search of the open tabs, the bookmarks and the history, in
the palette that Spotty has.

- **Haiku on x86_64**: the engine is built for arm64 alone, and all that has
  been tried was on air/OS.
- **The rest of sound**: what a page plays is heard, through the Media Kit.
  Not yet: the choice of where it plays, playing on once the media server has
  been restarted, and a microphone plugged in while Flit runs.
- **WebGL** is drawn by the system's own EGL, through ANGLE, on the GPU where
  the system has a driver for it. Neither of Mesa's two drivers tried has
  multisampling, which WebGL 2 needs, so ANGLE is patched to offer it and draw
  without: edges are then jagged. Not yet passed: all of Khronos's own tests,
  <https://github.com/KhronosGroup/WebGL>; pictures with transparency, copied
  into a texture, are the most of what fails.
- **WebAssembly's official tests**: Ladybird's own pass, built with
  `BUILD_TESTING` as `test-wasm` and run in the guest. The official ones need
  `wasm-tools` to be turned into what it reads.
- **Painting pages on the GPU**: only WebGL is.
- **Video calls**: a page calls itself, with a camera and a microphone of the
  Media Kit's. Meet shows a camera of 1280 by 720 with a background of its
  own. Meet hears the microphone. Not yet tried: a call there with another person.
- **At home in Haiku**: open tabs found from Spotty; a download's progress on
  its file in Tracker; links, pictures and files dragged out of a page and into
  it; people's details from Haiku's People files.
- **The browser's own**: more windows, private ones too, suggestions as an
  address is typed, extensions, printing, and passwords kept in the
  system's key store.
- **Where the person is**: Haiku has no way to tell, so every site is refused
  it, and Settings does not offer it.
- **What a page asks for and is refused unasked**: a passkey, a date or a
  colour. Each is a FIXME in
  `bridge/main.cpp`.
- **A drop-down list at its own place**: it opens at the pointer, as
  guitype's `Dialog.menu` does, so one opened by the keyboard is elsewhere.

The window comes first, as everything else is tried in it.

A page's frame is drawn by the engine in memory the window's program maps and
copies from: 2400 by 1300 pixels take 0.3 ms to copy and 2 ms to show in the
guest, and Haiku refuses a `BBitmap` over that memory. The bridge gives a
frame back to the engine only once it has been copied.
