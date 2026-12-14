# Phase 9 — Browser Artifacts

*(repeat per browser/profile: Chrome/Edge/Brave/other Chromium-based,
Firefox, Safari. Other Phase 9 families: [email.md](email.md),
[chat.md](chat.md), [cloud-sync.md](cloud-sync.md))*

**First, enumerate every profile** on every volume and for every user —
installed browsers, portable copies, and other OS accounts — before
concluding anything about browsing:

```bash
fls -r -p -o <off> <img> | grep -iE '/(places\.sqlite|History|Cookies|WebCache[^/]*\.dat|cookies\.sqlite|formhistory\.sqlite)$'
```

Then cross-check: every browser with execution, install or autostart
evidence (Prefetch, Amcache, Uninstall key, `Run` value, Start-menu LNK)
must map to an examined profile, or the notes must say why none exists.
A deleted portable copy does not mean the installed copy's history is gone.

**Open SQLite on a copy, never the exported evidence file.** SQLite may
checkpoint a `-wal` into the main file or create `-shm`/journal files just
by opening it. Copy the database *with* its `-wal`/`-shm` to a scratch
directory, or open read-only with `sqlite3 'file:<path>?immutable=1'`.
Note that a non-empty `-wal` can hold the most recent visits.

Chromium (Chrome/Edge/Brave; times are microseconds since 1601-01-01 UTC):
```bash
sqlite3 History ".headers on" "select datetime(v.visit_time/1000000-11644473600,'unixepoch') utc, u.url, u.title from visits v join urls u on u.id=v.url order by v.visit_time;"
sqlite3 History "select * from downloads;"
```

Firefox (`places.sqlite`; times are microseconds since 1970-01-01 UTC):
```bash
sqlite3 places.sqlite "select datetime(v.visit_date/1000000,'unixepoch') utc, v.visit_type, p.title, p.url from moz_historyvisits v join moz_places p on p.id=v.place_id order by v.visit_date;"
# downloads: moz_annos rows whose moz_anno_attributes.name is downloads/destinationFileURI or downloads/metaData
# bookmarks: moz_bookmarks (type=1) joined to moz_places on fk
# formhistory.sqlite: moz_formhistory (search-bar terms, typed form fields, first/last used)
# sessionstore.jsonlz4 + sessionstore-backups/: open tabs and closed tabs (mozlz4 = "mozLz40\0" + LZ4 block)
# cache2/entries/: cached pages with their own key URLs and times
```
Google search URLs from Firefox carry `client=firefox-…&q=`; a pattern
like `/search?q=` misses them — match `q=` anywhere in the query string.

- Extract history, download history, and search/typed-URL entries, with
  timestamps converted to the time zone recorded in Phase 4.
- Extract cookies, saved form/autofill data, and stored/saved
  credentials where recoverable (note the encryption dependency on OS user
  credentials, e.g. Windows DPAPI).
- Extract the browser cache and examine it even where history has been
  cleared — users very often clear history without separately clearing the
  cache, and cache entries carry their own access timestamps.
- Enumerate installed extensions and note anything that could affect
  interpretation of browsing activity (ad blockers, VPN/proxy extensions,
  download managers).
- Note whether private/incognito browsing was used or is configured by
  default. Private-mode activity is not written to the on-disk history
  database by design, so its absence there does not mean the activity did
  not occur — if it matters to the case, check memory (Phase 8), pagefile
  (Phase 7), and DNS/network artifacts for corroboration.

Push every account name, email address, and identifier into
`subject_id.md`, and dated events into `timeline.md`.
