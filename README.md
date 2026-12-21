# Flit

**A web browser for [Haiku](https://www.haiku-os.org).**

Flit browses the web in Haiku's own windows, tabs and controls. It plays video
and sound, can block adverts and trackers, and finds open tabs, bookmarks and
history from its address bar. Bookmarks and visited pages are ordinary files, which
Tracker and Spotty can find.

## Install

In Terminal, on Haiku on 64-bit Intel or AMD:

```sh
pkgman add-repo https://pkg.getsente.io/haiku/x86_64
pkgman install flit
```

On [air/OS](https://airos.works) on 64-bit ARM, the first line is
`pkgman add-repo https://pkg.getsente.io/airos/arm64`.

## Features

- **Tabs**: those of last time opened again, if you like, and a closed one brought back.
- **One address bar**: it opens an address, searches the web, and finds your open tabs, bookmarks and history as you type.
- **The site at a press**: whether its page came over a secure connection, and whether it may use your camera and microphone or notify you.
- **Bookmarks and history as files**: Tracker lists them, and Spotty finds them.
- **Video and sound**: on the full screen too.
- **Privacy**: adverts and trackers blocked, if you turn it on, and what is kept cleared when you ask.
- **Your choice of search**: DuckDuckGo, or one of seven others.

## Keys

| Keys | What they do |
|---|---|
| Alt+L | Go to the address |
| Down, Up | Pick a suggestion |
| Alt+T, Alt+W | Open a tab, close it |
| Alt+Shift+T | Reopen the tab closed last |
| Alt+1 to Alt+8, Alt+9 | Go to that tab, to the last one |
| Alt+Shift+Left, Alt+Shift+Right | Go to the tab beside |
| Alt+Left, Alt+Right | Go back, go forward |
| Alt+R | Reload, or stop |
| Alt+Shift+R | Reload with nothing taken from the copies kept |
| Alt+F | Find in the page |
| Alt+G, Alt+Shift+G | Find the next, the one before |
| Alt+=, Alt+-, Alt+0 | Zoom in, out, back to its own size |
| Alt+B | Bookmark the page |
| Alt+Shift+A | List the open tabs |
| Alt+H, Alt+D, Alt+comma | History, Downloads, Settings |
| Alt+Enter, F11 | The whole screen |
| Esc | Close the suggestions or the search |
| Alt and a press on a link | Open it in a tab behind; with Shift, in front |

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
