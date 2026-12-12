# Validation and manual testing

## Current status

The installed Forever OpenMap **v0.8.18** manifest was inspected on **2026-12-11** and declares interface **`16001`**. Source inspection and automated fixtures are development validation. The user installed the initial build and reported that it looked good except for the duplicate settings heading, which was visible in their genuine screenshot. This is a limited client smoke check; it does not establish detailed tooltip, performance, combat or compatibility results.

Version **0.1.0-alpha.2** addresses the heading with a checked private menu adapter: the same native checkbox is placed below **Show places to explore** in the existing section. The user subsequently reported that the revised build was good and authorized CurseForge publication. This confirms the general appearance and setting placement; detailed scrolling, resizing, combat, tooltip and compatibility checks remain pending. See the [integration notes](openmap-integration.md) for the private contracts and separate-section fallback.

## Automated checks

The stable **0.1.0** preparation retains the client-confirmed alpha.2 runtime and adds published-release workflow validation. The latest checks passed **66 Lua cases** and **30 Python cases**; all **8 Lua files** compile. The first public GitHub CI run also passed: [run 48914128680](https://github.com/brandonhenness/OpenMapExploration/actions/runs/48914128680).

Run from the repository root with Lua 5.1 and Python 3.10+:

```sh
lua tests/run.lua
python -m unittest discover -s tests -p 'test_*.py' -v
python tools/package.py --output dist/OpenMapExploration-dev-forever.zip
```

CI additionally runs `luac5.1 -p` on runtime and test Lua files. It fetches only the audited upstream exploration and menu modules at commit `c57b2f83c0ed986cc2c2aefb5cff3a64d1e4faee`, verifies their SHA-256 hashes, and runs the native-source smoke cases. The Lua harness loads the real companion modules into isolated fixtures for WoW frames, tooltips and the inspected OpenMap contracts. Python release tests use temporary archives and fake HTTP transports; they do not publish files.

Runtime checks cover default initialization, saved false/true preferences, repeated initialization and registration, suppression/restoration, pooled markers and refreshes, irregular polygons and boundaries, overlapping and adjacent areas, tooltip ownership/cleanup, map visibility and native exploration switches, discoveries, unrelated pin sets, incompatible dependencies and changed contracts. Menu fixtures cover native-row placement, duplicate-heading cleanup, measured row heights, other extension controls, repeated layouts and scrolling. Packaging checks cover required interface/dependency/SavedVariables metadata, a strict runtime allowlist, version stamping, tag classification, ZIP layout and publishing preflight/receipts.

Keep actual command output and counts in the validation record below. A fixture test that simulates a discovery does not establish that Forever's client event timing has been verified.

## Optional native source smoke test

`tests/upstream.lua` additionally executes an externally supplied, unmodified
OpenMap `Map/Explore.lua` against the real companion adapter. It supplies tiny
fictional exploration data and mocks client functions; no upstream source or map
data is copied into this repository. `tests/native_menu.lua` also exercises the
external `Map/Panel.lua` layout with mocked client widgets and the companion's
placement adapter. Set `OPENMAP_SOURCE` to the OpenMap addon directory, then run
the normal Lua suite:

```powershell
$env:OPENMAP_SOURCE = 'C:\path\to\OpenMap'
lua tests/run.lua
```

Without that environment variable, the optional tests report a skip. Use only a
trusted source directory: this test executes the supplied Lua file.

On **2026-12-11**, all **3 native-source smoke cases passed** against the installed
Forever OpenMap **v0.8.18** using Lupa's **Lua 5.1** runtime. They verified native
`BuildZone` path/pin sequencing, untouched indoor-only/count pins, exact native
tooltip name/progress formatting, stable view updates, concave-boundary exclusion,
setting restoration, discovery refresh with pooled pins and new progress, and
native zoom/exploration visibility. This remains offline validation: client input,
combat protection, event timing and visual performance require the matrix below.

## Manual client matrix

Every specific row below remains **pending** until someone records that check in Forever. The initial general client smoke report is recorded above. Record client build/interface, OpenMap and companion version, locale, character, zone, other map addons, date, result and any Lua error. Run the initial checks with other map addons disabled, then repeat the compatibility rows with the listed addons enabled.

| Check | Procedure and expected result | Status |
| --- | --- | --- |
| Defaults and settings location | On fresh companion SavedVariables, enable native Show places to explore. Hide exploration markers starts checked directly below it in the existing Unexplored areas section. Verify there is no empty duplicate heading, and check its native options entry. | Pending |
| Menu layout and scrolling | Resize the menu narrow/wide and short/tall, switch tabs repeatedly, change a checkbox and add/remove a favorite. The companion row remains beside native exploration, labels do not overlap, and the full content scrolls correctly. | Pending |
| Multiple zones | Test at least three zones with unexplored locations, including an irregular coastal area. Outlines keep their native shape, color, opacity and location. | Pending |
| Polygon bounds | Hover inside, on the edge and just outside concave boundaries; move across gaps between disjoint loops. Tooltips occur only over the corresponding geographical area. | Pending |
| Adjacent and overlapping areas | Pan until neighboring zones are visible together. Cross their boundaries and any overlaps slowly; tooltip selection stays stable and uses the correct zone's progress. | Pending |
| Zoom rules | Test below, at and above the native outline threshold. Zoomed-out count summaries stay present; area hover follows outline visibility. | Pending |
| Panning and zooming | Move the cursor through areas while repeatedly panning and zooming. No stale tooltip, flicker or visible hitch. Compare responsiveness with the companion disabled. | Pending |
| Player and party markers | Place friendly, party and raid markers near/in an unexplored area. Their visibility, clicks and tooltips remain normal and take priority. | Pending |
| Other map markers | Test player arrow, quests, gathering nodes, flights, boats, dungeons, raids, custom pins and waypoints. Their visuals and interactions remain normal. | Pending |
| Questie and gatherers | Repeat marker/hover tests with current Forever Questie and a gathering addon, separately and together. | Pending |
| Map size | Test windowed and maximized maps; move and resize the window, change UI scale and cross neighboring zones. Hover stays aligned. | Pending |
| Clicks and dragging | Drag through a polygon, click native map actions, place a waypoint and interact with a custom pin. No area frame captures input. | Pending |
| Drawing | Draw through outlined areas using OpenMap's drawing tools. No exploration tooltip obstructs the drawing and strokes remain normal. | Pending |
| Combat | Enter combat while the map is open; pan, zoom, inspect markers and discover an area where possible. No blocked action or taint error is introduced. | Pending |
| Discovery | Discover an outlined location while the map is open, and again while closed. Its outline/area hover disappears and remaining native progress updates on reopening. | Pending |
| Native setting off | Disable Show places to explore while hovering an area. Outlines, markers and companion tooltip disappear. Re-enable it and verify correct fresh behavior. | Pending |
| Companion setting off | Toggle Hide exploration markers while hovering. Native dots and dot tooltip regions return immediately; area hover stops. Repeat several times. | Pending |
| Map lifecycle | Repeatedly close/open the map in an area and outside it. No retained tooltip, invisible mouse region or duplicate settings entry. | Pending |
| Sessions and characters | Change the setting, reload, relog and switch characters. Account-wide preference persists without changing native preferences. | Pending |
| Disable/uninstall | Disable the companion and reload; repeat after removing its folder. Ordinary OpenMap dots/tooltips return without edits to OpenMap. | Pending |
| Unsupported dependency | Use a development fixture or separate test installation for missing/incompatible OpenMap. Native exploration remains usable and no repetitive errors appear. | Pending |

## Development package

Build `dist/OpenMapExploration-dev-forever.zip` using the command above. Extract its `OpenMapExploration/` directory into the Forever AddOns directory beside OpenMap. The package contains only the manifest, three runtime Lua files and license; tests, docs, workflows, source references and branding are excluded.

## Validation record

For **0.1.0-alpha.1** on **2026-12-11**, **46 companion behavioral cases and 3 installed native-source cases passed** (**49 passed, 0 failed**) under Lua 5.1. Lua 5.1 `loadfile` syntax checks passed for all **5 runtime/test files**. The companion tests include contract failures, settings persistence, restoration, polygon holes and concavities, tooltip ownership and native marker pooling. **22 Python packaging/publishing cases passed**; manifest and runtime ZIP validation also passed. No publication was performed.

Python compilation, syntax checks on **5 Bash workflow blocks**, and `git diff --check` also passed for alpha.1. That historical development ZIP was **17,816 bytes**, with exactly the manifest, two runtime Lua files and license. Its SHA-256 was `d5ce67f28d25db8fd00c20022b89109a5b8770457fdb1bfd5dc2f35397ed2173`.

For **0.1.0-alpha.2** on **2026-12-11**, **66 Lua cases passed, 0 failed**: 46 exploration/settings fixtures, 11 menu fixtures, 3 cases executing native exploration code, and 6 cases executing the installed native menu's layout routine with mocked frames. All **8 runtime/test Lua files** passed Lua 5.1 compilation. **22 Python tests**, Python compilation, **5 Bash workflow block** syntax checks, manifest/ZIP validation, and `git diff --check` passed.

The final project-stamped upload ZIP contains **5 runtime/license files** and is **21,031 bytes**. Its SHA-256 is `1a7aa74348ef7944a369e00ec6dbe0de9850a0cd11b5d1f20def9d01681dccc5`. Its manifest declares CurseForge project **1868632** and the actual project website. The original installed alpha.1 companion was backed up before the update under `.research/install-backups/menu-placement-20261212T002902Z/`. Only the companion files are updated; OpenMap's source and saved preferences are untouched. The user confirmed the revised setting placement after reloading and authorized publication of alpha.2.

The earlier alpha validation above preceded hosted automation. Hosted branch CI, tag validation and stable publication have now completed successfully; authenticated preflight verified Forever **1.60.1**, game-version ID **17053**, type **88568**. Client rows above remain pending independently of automated checks and release-channel selection.

## Initial CurseForge submission

On **2026-12-11**, the alpha.2 archive identified above was submitted exactly once to project **1868632**. The author portal confirmed **file 10233238**, channel **Alpha**, version **1.60.1**, status **Under Review**. The file edit view retained the changelog and required OpenMap dependency. Automatic publication after approval was selected. A round-trip download from the portal-provided CDN URL returned HTTP 200 and exactly **21,031 bytes**, matching the submitted ZIP SHA-256 `1a7aa74348ef7944a369e00ec6dbe0de9850a0cd11b5d1f20def9d01681dccc5`. Moderator approval and the public project/file listing remain unconfirmed. See the [release ledger](releases/0.1.0-alpha.2.json) and [author receipt](https://authors.curseforge.com/#/projects/1868632/files/10233238).

The downloaded CDN archive also passed CRC and exact five-member allowlist checks. Its manifest declares interface `16001`, version `0.1.0-alpha.2`, required dependency `OpenMap`, and CurseForge project `1868632`. The local publication receipt is preserved at `.research/curseforge-upload-receipt-0.1.0-alpha.2.json`.

## Stable 0.1.0 distribution

The user explicitly authorized stable publication after the limited client smoke
check. Runtime behavior is unchanged from alpha.2. Source commit
`742964f9dbfaffb9dc84a491728e5612603dc757`, tag **v0.1.0**, passed hosted CI and
release validation with **66 Lua cases** and **30 Python cases**. The
[release-published workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/48918206258)
completed validation and publication successfully.

The [regular GitHub Release](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.1.0)
is published. Its durable receipt confirms CurseForge **file 10234952** on the
**Release** channel for **1.60.1**. The author portal confirmed **Under Review**,
persisted stable release notes and required **OpenMap** dependency. The new
project still awaits moderator approval before the public listing.

The stable ZIP contains **five runtime/license files**, **21,026 bytes**, SHA-256
`087dc5cad41d126f92751fe4384f7490283c300a5960da0329d90a222da64141`.
The downloaded GitHub ZIP/checksum, local archive, and HTTP-200 CurseForge CDN
response match byte-for-byte; all five members were checked against tagged source.
Verification was recorded at `2026-12-12T02:20:26.662684Z` in
`.research/0.1.0-distribution-verification.json`. See the
[stable release ledger](releases/0.1.0.json). These distribution checks do not
complete the pending manual client matrix.
