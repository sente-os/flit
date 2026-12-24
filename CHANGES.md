# Changes

## 0.2.0 (2026-12-24)

Flit takes Firefox's extensions.

### New

- *Extensions*, in the menu, is a page to find Firefox's extensions in Mozilla's
  catalogue and install them; to turn those installed on and off, update and
  remove them, and open their settings. Flit first says what one may do, and
  asks. One can be installed from a file too.
- An extension has a button right of the address, with its badge, and opens its
  popup under it. *In toolbar*, behind the three dots in Extensions, takes the
  button away and puts it back.

### Changed

- The search of History and *Find in page* are the system's text field, with a
  magnifying glass in it, as in the other apps.
- A tab's loudspeaker and cross, and the magnifying glass of a search, are drawn
  as in the other apps.
- Its description in Bento and HaikuDepot is the one on its page at
  getsente.io.

### Fixed

- A long title or address no longer makes the History and Bookmarks menus as
  wide as the screen: it is cut.
- Ladybird's licence is installed with Flit, beside those of the libraries it is
  built with.

## 0.1.3 (2026-12-22)

Its link in HaikuDepot opens its source on GitHub.

### Changed

- Flit's link in HaikuDepot opens its page on GitHub, where its source is.

## 0.1.2 (2026-12-21)

A link opened from another program brings Flit to the front.

### New

- A tab shows a turning ring in place of its site's icon while its page loads.

### Fixed

- Flit comes to the front when another program opens a link in it: it stayed
  behind that program, as if nothing had happened.
- The star of a bookmark is whole: its right end was cut off.

## 0.1.1 (2026-12-21)

A web page held in a sandbox can no longer act outside it.

### Fixed

- A page in a sandbox can no longer run a script in the page around it, and a
  popup it opens stays in the sandbox too.
- A press on a source archive of a GitHub release downloads it: nothing
  happened.
- Home and End reach the top and the bottom of a long page at once, and the
  mouse's wheel no longer scrolls past where it should stop.

## 0.1.0 (2026-12-21)

The first release: a web browser in Haiku's own windows, tabs and controls.

### New

- Tabs, which can open again as they were left, and one closed by mistake
  brought back.
- One address bar, which opens an address, searches the web, and finds open
  tabs, bookmarks and pages visited.
- A press on the site's icon tells whether its page came over a secure
  connection, and whether the site may use the camera and the microphone or
  show notifications.
- Bookmarks and pages visited are files, which Tracker lists and Spotty finds.
- Video and sound, on the full screen too.
- Adverts and trackers blocked, once it is turned on.
- Downloads, words found in a page, zoom, and a choice of search engine.

### Known

- There is no printing, no private window and no keeping of passwords yet.
