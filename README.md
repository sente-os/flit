# Flit

**A web browser for [Haiku](https://www.haiku-os.org).**

Flit browses the web in Haiku's own windows, tabs and controls. It plays video
and sound, can block adverts and trackers, and has one search for open tabs,
bookmarks and history. Bookmarks and visited pages are ordinary files, which
Tracker and Spotty can find.

[![ci](https://img.shields.io/github/actions/workflow/status/sente-os/flit/ci.yml?branch=main&label=ci)](https://github.com/sente-os/flit/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/sente-os/flit?label=release)](https://github.com/sente-os/flit/releases)
[![licence](https://img.shields.io/badge/licence-MIT-blue)](LICENSE)
![For Haiku](https://img.shields.io/badge/for-Haiku-f2cb5c)

<p align="center"><img src="https://raw.githubusercontent.com/sente-os/packages/main/registry/flit/screenshot-1.png" width="820" alt="Flit showing a travel guide to London, with other pages in its tabs"></p>

## Features

- **Tabs**: those of last time opened again, if you like, and a closed one brought back.
- **One address bar**: it opens an address, searches the web, and finds your open tabs, bookmarks and history as you type.
- **The site at a press**: whether its page came over a secure connection, and whether it may use your camera and microphone or notify you.
- **Bookmarks and history as files**: Tracker lists them, and Spotty finds them.
- **Video and sound**: on the full screen too.
- **Privacy**: adverts and trackers blocked, if you turn it on, and what is kept cleared when you ask.
- **Your choice of search**: DuckDuckGo, or one of seven others.

<p align="center"><img src="https://raw.githubusercontent.com/sente-os/packages/main/registry/flit/screenshot-2.png" width="820" alt="London typed in Flit's address bar, with the open tabs, bookmarks and history it found"></p>

<p align="center"><img src="https://raw.githubusercontent.com/sente-os/packages/main/registry/flit/screenshot-3.png" width="820" alt="A site's connection and permissions, open under Flit's address bar"></p>

## Install

On Haiku, 64-bit Intel or AMD:

```sh
pkgman add-repo https://pkg.getsente.io/haiku/x86_64
pkgman install flit
```

On [air/OS](https://airos.works), 64-bit ARM:

```sh
pkgman add-repo https://pkg.getsente.io/airos/arm64
pkgman install flit
```

## Contributing

See [AGENTS.md](AGENTS.md).

## Credits

Flit is based on [Ladybird](https://ladybird.org), © the Ladybird
contributors, under the BSD 2-Clause licence: its source is named in
`package/ports/ladybird/source`, with our changes to it beside. It is no
release of the Ladybird Browser Initiative's, whose name and logo are its
trademarks.

## Licence

Our own work is under MIT, copyright Sente. See [LICENSE](LICENSE).
