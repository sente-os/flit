# Changes

## 0.1.1 (2026-12-21)

Pages that a site shuts in a sandbox stay in it.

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

- Closing Flit while a video plays can leave the system unable to start a
  browser until it is restarted.
- There is no printing, no private window and no keeping of passwords yet.
