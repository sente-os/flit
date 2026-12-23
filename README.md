# Flit

**A web browser for [Haiku](https://www.haiku-os.org).**

Flit is based on [Ladybird](https://ladybird.org), an independent web browser
with a new engine, written from scratch and backed by a non-profit. The pages
you visit and the bookmarks you keep turn up in Spotty, next to your apps and
files. It can block adverts and trackers, with no extension to install.

[![ci](https://img.shields.io/github/actions/workflow/status/sente-os/flit/ci.yml?branch=main&label=ci)](https://github.com/sente-os/flit/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/sente-os/flit?label=release)](https://github.com/sente-os/flit/releases)
[![licence](https://img.shields.io/badge/licence-MIT-blue)](LICENSE)
![For Haiku](https://img.shields.io/badge/for-Haiku-f2cb5c)

<p align="center"><img src="https://raw.githubusercontent.com/sente-os/packages/main/registry/flit/screenshot-1.png" width="820" alt="Flit showing a travel guide to London, with other pages in its tabs"></p>

## Features

- **Part of your desktop**: press Alt+Space, and [Spotty](https://github.com/sente-os/spotty) finds a page you read last week, even when Flit is closed.
- **A calmer web**: block adverts and trackers, and stop videos from starting by themselves.

Ladybird is still in alpha, so some websites will not work in Flit yet, and it
may crash at times. Printing, private windows and saved passwords are still to
come.

<p align="center"><img src="https://raw.githubusercontent.com/sente-os/packages/main/registry/flit/screenshot-2.png" width="820" alt="London typed in Flit's search box, with the open tabs, bookmarks and visited pages it found"></p>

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
contributors, under the BSD 2-Clause licence, which is installed with Flit in
`lib/flit/licences`: its source is named in
`package/ports/ladybird/source`, with our changes to it beside. It is no
release of the Ladybird Browser Initiative's, whose name and logo are its
trademarks.

## Licence

Our own work is under MIT, copyright Sente. See [LICENSE](LICENSE).
