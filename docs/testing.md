# Validation and manual testing

## Current status

Stable **0.2.3** is published and its official package is installed locally.
Its release-label-independent checks and optional settings isolation passed the
automated checks below. Fresh client confirmation after `/reload` remains pending.

On **2026-12-16**, installed **OpenMap v0.8.19.1** exposed another release-label
failure: companion 0.2.2's parser accepted only three numeric components. The
hotfix's API and exploration/menu integration sources are unchanged from
v0.8.19. Release **0.2.3** ignores OpenMap's release label and checks the
Forever client, API major 1/version 7+, and required exploration features instead.
It also isolates optional menu and native-options failures from map rendering.
Fresh client confirmation after `/reload` remains pending.

On **2026-12-15**, the installed OpenMap was **v0.8.19**. Its unchanged API and
exploration contracts were rejected by the companion's exact v0.8.18 checks.
Release **0.2.2** requires stable OpenMap v0.8.18 or newer,
API major 1/version 7 or newer, and the existing feature and structure checks.
It preserves the existing settings. New client confirmation after `/reload`
remains pending.

The installed Forever OpenMap **v0.8.18** manifest was inspected on **2026-12-11** and declares interface **`16001`**. Source inspection and automated fixtures are development validation. The user installed the initial build and reported that it looked good except for the duplicate settings heading, which was visible in their genuine screenshot. This is a limited client smoke check; it does not establish detailed tooltip, performance, combat or compatibility results.

Version **0.1.0-alpha.2** addresses the heading with a checked private menu adapter: the same native checkbox is placed below **Show places to explore** in the existing section. The user subsequently reported that the revised build was good and authorized CurseForge publication. This confirms the general appearance and setting placement; detailed scrolling, resizing, combat, tooltip and compatibility checks remain pending. See the [integration notes](openmap-integration.md) for the private contracts and separate-section fallback.

The published **0.2.0** release uses gray boundaries at default alpha `0.4` and native gold at alpha `0.9` for the hovered area, controlled by the existing **Hide exploration markers** setting. **Area border opacity** adjusts idle borders from 0–100% in 1% steps in the menu and native options, with an account-wide saved preference. The user's screenshot confirmed the earlier slider rendered at 40% and their report confirmed adjustment worked; its style differed from OpenMap's existing controls. The revised style uses `MinimalSliderWithSteppersTemplate` when available, matching OpenMap's thumb, arrows, icon, fonts, spacing and gold percentage, with a standard WoW fallback. That style change still needs a fresh client visual check; detailed slider interaction and hover checks remain pending.

The optional **Shade unexplored areas** change adds an account-wide checkbox,
off by default, directly below **Show places to explore** and in native options.
**Hide exploration markers** and **Area border opacity** follow it. It fills
the actual unexplored polygons, preserving holes and gaps, independently of
marker hiding. Idle fill uses dark gray at alpha `0.16`; existing area hover uses
gold at alpha `0.20`. It follows native exploration visibility, zoom and discovery
and is separate from OpenMap's **Darken unexplored areas** terrain setting.
Client fill appearance, clipping, seams, interaction and combat checks remain
pending; previous slider validation does not cover the new renderer.

The published **0.2.1** release adds **Area shading opacity** directly below
the shading checkbox, before marker hiding. It defaults to 16%, saves account-wide,
and updates fills immediately from 0–100% in 1% steps independently of border
opacity. Hover uses 1.25 times the selected alpha, capped at 100%; 0% stays
transparent. Both opacity sliders use the same native control style.

## Automated checks

Stable **0.2.3** passed **129 Lua cases
against each of v0.8.18, v0.8.19 and installed v0.8.19.1**, **31 Python cases**,
compilation of all **11 Lua files**, syntax checks for **7 Bash workflow blocks**,
and manifest/ZIP validation. Regression cases cover four-part hotfix labels,
other or missing release metadata, retained API/feature validation and optional
settings failures. Authenticated
[preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/50007034069),
[hosted CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/50007218127)
and the [release workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/50007471438)
all succeeded. These checks do not complete the manual client matrix.

Stable **0.2.2** passed **125 Lua cases against each of OpenMap v0.8.18 and
v0.8.19**, **31 Python cases**, compilation of **11 Lua files**, syntax checks
for **7 Bash workflow blocks**, and manifest/ZIP validation. Authenticated
[preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49511640490),
[hosted CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49511855750)
and the [release workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49512115436)
all succeeded. Client confirmation remains separate and pending.

Stable **0.2.1** passed **120 Lua tests and 31 Python tests**, compilation of all
**10 Lua files**, and manifest/ZIP validation. Authenticated
[preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49060705866),
[hosted CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49060770161)
and the [release workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49060844149)
all succeeded. These checks do not establish client appearance or complete the
manual matrix.

Stable **0.2.0** passed **111 Lua cases** and **31 Python cases**, compilation of all **10 Lua files**, syntax checks for all **7 Bash workflow blocks**, and manifest/ZIP validation. [Hosted CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49053836952) and the [release distribution workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49053909686) completed successfully. The [authenticated CurseForge preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49053606143) also passed. These results remain separate from the pending manual client checks.

The stable **0.1.0** preparation retained the client-confirmed alpha.2 runtime and added published-release workflow validation. Its checks passed **66 Lua cases** and **30 Python cases**; all **8 Lua files** compiled. The first public GitHub CI run also passed: [run 48914128680](https://github.com/brandonhenness/OpenMapExploration/actions/runs/48914128680). These historical counts precede the 0.2.0 changes.

Run from the repository root with Lua 5.1 and Python 3.10+:

```sh
lua tests/run.lua
python -m unittest discover -s tests -p 'test_*.py' -v
python tools/package.py --output dist/OpenMapExploration-dev-forever.zip
```

CI additionally runs `luac5.1 -p` on runtime and test Lua files. It fetches only the audited upstream exploration and menu modules at commits `c57b2f83c0ed986cc2c2aefb5cff3a64d1e4faee` (v0.8.18), `bd241ab0569f8c37ac732295188cbb5a3e70d43f` (v0.8.19) and `1d70890763aa555546198888dfd4add5400a4cae` (v0.8.19.1), verifies their SHA-256 hashes, and runs the Lua suite against each. The Lua harness loads the real companion modules into isolated fixtures for WoW frames, tooltips and the inspected OpenMap contracts. Python release tests use temporary archives and fake HTTP transports; they do not publish files.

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

Native tests use the external source's `OpenMap.toc` version. For downloaded
reference modules without a manifest, also set `OPENMAP_TEST_VERSION` to the
audited version, for example `v0.8.19.1`. If a manifest is present, an explicit
version must match it.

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
| Defaults and settings location | On fresh companion SavedVariables, enable native Show places to explore. The existing Unexplored areas section shows Shade unexplored areas unchecked directly below it, Area shading opacity at 16%, Hide exploration markers checked, then Area border opacity at 40%. Verify there is no empty duplicate heading, and check all four native options entries. | Pending |
| Hotfix updates | With companion 0.2.3 and OpenMap v0.8.19.1, reload with saved marker, shading and opacity preferences. Map features and available settings continue working; the four-part release label does not disable the companion. Confirm saved values are retained. | Pending |
| Optional settings failures | In a separate fixture/test installation, remove the native options factory or make menu registration, refresh or options notifications throw. Existing map rendering, area hover and saved preferences remain functional; available settings paths remain usable without repeated errors. | Pending |
| Opacity slider | Drag Area border opacity from 0% through intermediate values to 100% in both the menu and native options. Idle borders update immediately, the displayed percentages stay synchronized, and hover highlights remain at 90%. Turn either exploration setting off and verify the slider disables. | Pending |
| Shading opacity slider | Enable shading and drag Area shading opacity from 0% through intermediate values to 100% in the menu and native options. Fill changes immediately while border opacity stays unchanged. Hover remains transparent at 0%, becomes slightly stronger gold at intermediate values, and never exceeds 100%. Turn shading or native exploration off and verify only the relevant slider disables; marker hiding does not disable shading opacity. | Pending |
| Slider appearance | Compare both companion opacity sliders with OpenMap's existing sliders: native bronze diamond thumb and stepper arrows, matching icon size, fonts, spacing and gold percentage. Verify arrow clicks adjust by 1%, and check the standard fallback in a client fixture without the native template. | Pending |
| Menu layout and scrolling | Resize the menu narrow/wide and short/tall, switch tabs repeatedly, change a checkbox and add/remove a favorite. Both companion checkboxes and sliders remain beside native exploration, labels do not overlap, and the full content scrolls correctly. The controls hide outside Look. | Pending |
| Polygon shading | Enable Shade unexplored areas. Dark gray fill follows the actual outlined areas, including concave edges and multiple islands; holes and gaps remain clear. Hover with marker hiding enabled to highlight the selected fill gold, then exit. Test with marker hiding off: fill remains and native dots retain their tooltips. The border opacity slider continues to affect borders only. | Pending |
| Shading lifecycle and rendering | Toggle shading off/on, pan and zoom repeatedly, resize the map, change UI scale and cross neighboring zones. Check fill alignment, shared edges, seams and viewport clipping. Close/reopen the map and discover a shaded area; no old fill remains. Compare responsiveness with shading off. | Pending |
| Multiple zones | Test at least three zones with unexplored locations, including an irregular coastal area. Idle outlines are gray at the selected opacity (default alpha 0.4), preserving native shape, thickness and location; the hovered area's full boundary highlights gold (alpha 0.9). | Pending |
| Polygon bounds | Hover inside, on the edge and just outside concave boundaries and holes; move across gaps between disjoint loops. Tooltips and gold highlighting occur only over the corresponding geographical area; all loops return to gray on exit. | Pending |
| Adjacent and overlapping areas | Pan until neighboring zones are visible together. Cross their boundaries and any overlaps slowly; tooltip selection stays stable and uses the correct zone's progress. Only the selected area highlights; the previous one returns to gray. | Pending |
| Zoom rules | Test below, at and above the native outline threshold. Zoomed-out count summaries stay present; area hover follows outline visibility. | Pending |
| Panning and zooming | Move the cursor through areas while repeatedly panning and zooming, including far enough to evict and rebuild a zone. No stale tooltip, stuck gold highlight, flicker or visible hitch. Compare responsiveness with the companion disabled. | Pending |
| Player and party markers | Place friendly, party and raid markers near/in an unexplored area. Their visibility, clicks and tooltips remain normal and take priority. | Pending |
| Other map markers | Test player arrow, quests, gathering nodes, flights, boats, dungeons, raids, custom pins and waypoints. Their visuals and interactions remain normal. | Pending |
| Questie and gatherers | Repeat marker/hover tests with current Forever Questie and a gathering addon, separately and together. | Pending |
| Map size | Test windowed and maximized maps; move and resize the window, change UI scale and cross neighboring zones. Hover stays aligned. | Pending |
| Clicks and dragging | Drag through a polygon, click native map actions, place a waypoint and interact with a custom pin. No area frame captures input. | Pending |
| Drawing | Draw through outlined areas using OpenMap's drawing tools. Exploration tooltips and gold highlights yield during drawing; strokes remain normal. | Pending |
| Combat | With polygon shading enabled, enter combat while the map is open; pan, zoom, inspect markers and discover an area where possible. Verify fill alignment through the combat map transition and no blocked action or taint error. | Pending |
| Discovery | Discover an outlined location while the map is open, and again while closed. Its outline/area hover disappears, remaining native progress updates on reopening, and reused lines have the correct idle/hover styling. | Pending |
| Native setting off | Disable Show places to explore while hovering a shaded area. Outlines, fill, markers and companion tooltip disappear. Re-enable it and verify correct fresh behavior. | Pending |
| Companion setting off | Toggle Hide exploration markers while hovering. Native dots, dot tooltip regions and original gold outline opacity return immediately; area hover stops. Re-enable it and verify gray idle outlines and gold hover. Repeat several times. | Pending |
| Map lifecycle | Repeatedly close/open the map in an area and outside it. No retained tooltip, stuck gold highlight, invisible mouse region or duplicate settings entry. | Pending |
| Sessions and characters | Change marker hiding, both opacities and shading, reload, relog and switch characters. All account-wide preferences persist without changing native preferences. Upgrading the earlier fixed-opacity build starts border opacity at 40%; an explicit saved opacity, including 25%, remains selected. Shading starts off and its opacity starts at 16% without saved preferences. | Pending |
| Disable/uninstall | Disable the companion and reload; repeat after removing its folder. Ordinary OpenMap dots, tooltips and outline styling return without edits to OpenMap. | Pending |
| Unsupported dependency | Use a development fixture or separate test installation for missing OpenMap, an incompatible public API or changed required exploration/shading contracts. Native exploration remains usable; failed shading clears its fill without disabling ordinary markers or borders, and no repetitive errors appear. Changing only the release label must not cause a failure. | Pending |

## Development package

Build `dist/OpenMapExploration-dev-forever.zip` using the command above. Extract its `OpenMapExploration/` directory into the Forever AddOns directory beside OpenMap. The package contains only the manifest, four runtime Lua files (`OpenMapShade.lua`, `OpenMapAdapter.lua`, `OpenMapMenu.lua` and `Core.lua`) and license: six files total. Tests, docs, workflows, source references and branding are excluded.

## Validation record

Stable **0.2.3** was published on **2026-12-17** at `2026-12-17T08:11:23Z`
from source `ab7687a077af87e329f29730f2f13f6fd3a55b75`. GitHub Release
**486026527** is regular and published; CurseForge accepted **Release file
10375709** for Forever **1.60.1**. Both validation and publication jobs passed,
and the release body matches `docs/release-notes-0.2.3.md`.
Verification at `2026-12-17T08:12:17.812288+00:00` confirmed matching GitHub and
HTTP-200 CurseForge CDN bytes, all **six members** matching source: **27,772 bytes**,
SHA-256 `d365795dee9114e99fcd9c38fbe6908f18c16302908e4b21d4a45f0f21be7974`.
All six official files were installed and byte-verified after checking the backup
under `.research/install-backups/release-0.2.3-20261217T080800Z/`. Public listing,
moderation and fresh client checks remain unverified; the updated project
description is prepared locally only. See the [0.2.3 ledger](releases/0.2.3.json).

For the unreleased **capability-based compatibility fix** on **2026-12-16**,
**129 Lua cases passed against each native v0.8.18, v0.8.19 and installed
v0.8.19.1 source**. **31 Python cases**, all **11 Lua compilation checks**,
syntax checks for **7 Bash workflow blocks**, manifest/ZIP validation and
`git diff --check` passed. The six-file development ZIP SHA-256 is
`17d3e4a2e232b4e36309ee22516077aa104351b3a41721333a047dab27943b92`.
Installed `Core.lua`, `OpenMapAdapter.lua` and `OpenMapMenu.lua` were backed up
under `.research/install-backups/capability-compatibility-20261217T051701Z/`,
updated and hash-verified against the workspace. Client confirmation remains
pending after `/reload`; no new release was published for this local fix and
the 0.2.2 archive remains unchanged.

Stable **0.2.2** was published on **2026-12-15** at `2026-12-15T09:52:03Z`
from source `f4de39a3a1d651bffbbe188dbb3de525f4ce3659`. GitHub Release
**482987234** is regular and published; CurseForge accepted **Release file
10322985** for Forever **1.60.1**. The release body matches the versioned notes.
Verification at `2026-12-15T09:52:44.528033+00:00` confirmed matching GitHub and
HTTP-200 CurseForge CDN bytes, all **six members** matching source: **27,761 bytes**,
SHA-256 `502539eebf37a5085a05d82c9053ef562b4f595ee6492cb971146e878ce4644a`.
All six official files were installed and byte-verified after checking the backup
under `.research/install-backups/release-0.2.2-20261215T094857Z/`. Public listing,
moderation and fresh client checks remain unverified; the project description is
prepared locally only. See the [0.2.2 ledger](releases/0.2.2.json).

For the revised **minimum-version policy** on **2026-12-15**, **125 Lua cases
passed against each of v0.8.18 and installed v0.8.19**, and all **11 Lua files**
compiled. New fixtures accept later patch/minor/major release numbers with the
compatible public API, including additive API version 8, while rejecting older,
malformed or prerelease versions and old/invalid or incompatible API versions.
Existing capability, rendering, menu, persistence and fallback checks remain.
Manifest/ZIP validation and `git diff --check` passed; the earlier 31 Python
packaging cases passed before this runtime-only policy revision.

The development ZIP SHA-256 is
`77c88f039f5acf2f760667d78a409fca96dc24980c432937837da3b7ba819c5e`.
Both updated runtime files were installed and hash-verified after backup under
`.research/install-backups/minimum-openmap-version-20261215T094112Z/`.
Client confirmation remains pending after `/reload`; published archives are unchanged.

For the unreleased **OpenMap v0.8.19 compatibility fix** on **2026-12-15**,
**123 Lua cases passed against each audited native source**: the installed
v0.8.19 and pinned v0.8.18 reference. **31 Python cases**, compilation of all
**11 Lua files**, syntax checks for **7 Bash workflow blocks**, manifest/ZIP
validation and `git diff --check` passed. Tests cover the shared version check,
unchanged saved preferences, area hover/shading, both menu sliders and refusal
of unaudited versions. Native smoke tests now use the actual source version.

The six-file development ZIP SHA-256 is
`f8e666a5d08abf4f702778bedd58d20071279e649a038f9a52811f91cc78c475`.
Installed `OpenMapAdapter.lua` and `OpenMapMenu.lua` were backed up under
`.research/install-backups/openmap-0819-20261215T093625Z/`, updated and
hash-verified against the workspace. Client confirmation after `/reload` remains
pending. No new release was published for this local compatibility fix.

For stable **0.2.1** on **2026-12-12**, source
`550db94f63760e9344e56f67f86a62bf33da07aa` passed the checks above and was
published through the release workflow. The official six-file ZIP was installed
after backing up the prior files under
`.research/install-backups/release-0.2.1-20261213T031854Z/`; all six installed files
were verified byte-identical to the official archive. See the distribution record
below and [release ledger](releases/0.2.1.json). Client checks remain pending.

For the unreleased **shading opacity slider** on **2026-12-12**, **120 Lua cases
and 31 Python cases passed**, all **10 Lua files** compiled under Lua 5.1, and
manifest/ZIP validation passed. The Lua run included the installed native
exploration and menu sources. Coverage includes independent saved opacities,
live fill updates without rebuilding geometry, transparent hover at 0%, capped
hover alpha, native steppers, fallback controls, disabled states and wrapped
menu layout with both sliders. Client appearance remains pending after `/reload`.

The six-file development ZIP SHA-256 is
`ffdcfe4f25fa60603373b5919468a7e5ca2e8274ab09c10a6b958488ae455828`.
The four installed runtime Lua files were backed up under
`.research/install-backups/shading-opacity-20261213T031309Z/`, updated and
hash-verified against the workspace. The published 0.2.0 package remains the
previous release.

On **2026-12-12**, the prepared [CurseForge description](curseforge-description.md) was published through the existing author session. The portal confirmed **Changes saved successfully**; reloading retained the 0.2.0 content, properly rendered headings and lists. The refreshed public project page showed the new description and **0.2.0 / file 10265319** as the main Release for Forever. The README and release ledger now record public availability. This documentation check does not establish in-game rendering results.

For stable **0.2.0** on **2026-12-12**, **111 Lua cases and 31 Python cases passed**, all **10 Lua files** compiled under Lua 5.1, all **7 Bash workflow blocks** passed syntax checks, and manifest/ZIP validation plus `git diff --check` passed. The menu and native options put shading directly below **Show places to explore**. The authenticated [CurseForge preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49053606143), [hosted CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49053836952) and [release validation/publication](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49053909686) completed successfully. These are offline checks and do not complete the manual client matrix.

For **optional polygon shading** on **2026-12-12**, **110 Lua cases passed, 0 failed**, including 15 geometry/rendering cases and native exploration/menu smoke tests. All **10 Lua files** compiled under Lua 5.1; **30 Python tests**, manifest/ZIP validation and `git diff --check` passed. Checks include concavities, holes, nested islands, disconnected areas, partial rendering failures, saved settings, independent native dots, visibility, discovery, pooling and native checkbox layout.

An additional offline check decomposed all **548 native outlined regions** into **4,291 trapezoids**. All **526,628 deterministic membership samples** matched the adapter's polygon hit testing without overlapping fills. This validates geometry against the installed source; client rendering, seams, clipping, combat and performance still need the manual checks above.

The six-file development ZIP SHA-256 is `4fece1a9e6565de53095b1b0a3edefb196d833616da2dacf8baeb1a4ef4e840a`. Existing installed files were backed up under `.research/install-backups/polygon-shading-20261213T014923Z/`; the four Lua modules and manifest were installed and hash-verified against the workspace. After `/reload`, enable **Look > Unexplored areas > Shade unexplored areas** to check the new fill.

For the **40% default and native slider style** on **2026-12-12**, **84 Lua cases passed, 0 failed**, including native exploration and menu layout smoke tests. All **8 Lua files** compiled under Lua 5.1; **30 Python tests**, manifest/ZIP validation and `git diff --check` passed. New checks cover retained saved opacity, native stepper callbacks, 1% arrow changes, percent formatting, synchronization, disabled controls and fallback when the template is unavailable.

The development ZIP SHA-256 is `d1e7858f15a06f46d9b0cf7c7b2cba67a5daefb45e15bfd42cb8149105347a24`. The installed `OpenMapAdapter.lua` and `OpenMapMenu.lua` were backed up under `.research/install-backups/native-opacity-slider-20261213T013404Z/`, updated and hash-verified against the final workspace files. The new client appearance remains pending verification after `/reload`.

For the initial **opacity slider update** on **2026-12-12** (before the 40% default and native slider style), **81 Lua cases passed, 0 failed**, including native exploration and menu layout smoke tests. All **8 Lua files** compiled under Lua 5.1; **30 Python tests**, manifest/ZIP validation and `git diff --check` passed. Checks cover the 25% default, retained and normalized saved values, immediate opacity changes, independent hover highlighting, slider synchronization, disabled states, wrapping, scrolling and tab cleanup.

The updated development ZIP SHA-256 is `1e145c2dcd3d576b148de06f5a3e1f000ad7ae5a2ec2fb1c64ad0a9294d7f7b3`. All three installed companion Lua files were backed up under `.research/install-backups/opacity-slider-20261213T012506Z/`, updated and hash-verified against the workspace. Client visual validation of the slider remains pending after `/reload`.

For the initial **unreleased outline styling** on **2026-12-12** (the fixed 18% preview, before the opacity slider), **72 Lua cases passed, 0 failed**, including the installed native exploration and menu smoke tests; all **8 Lua files** compiled under Lua 5.1. **30 Python tests**, manifest/ZIP validation and `git diff --check` passed. Coverage includes gray idle outlines, per-area multi-loop highlighting, holes, exact native RGBA restoration, interaction cleanup, pooled-line reuse and rollback after a partial rendering failure.

The development ZIP SHA-256 is `312cc54271a0e525483d9299feee8e676f6e74cc12e96cb0b60b128ac40280f1`. The installed companion's `OpenMapAdapter.lua` and `Core.lua` were backed up under `.research/install-backups/quiet-outlines-20261213T011456Z/`, updated and hash-verified against the workspace files. Client visual validation remains pending after `/reload`.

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


## Stable 0.2.0 distribution

Source commit `08a1e9c074f4f7acee245db170a73604c187e3cc`, tag **v0.2.0**, is the exact source of [GitHub Release 480008853](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.0). It was published as a regular release (`draft=false`, `prerelease=false`) at `2026-12-13T01:59:26Z`, on **December 12, 2026** in America/Los_Angeles.

The distribution workflow confirmed CurseForge **file 10265319**, project **1868632**, channel **Release**, for Forever **1.60.1**. Its [durable upload receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.0/curseforge-upload-receipt.json) records acceptance. Both the GitHub archive and CurseForge CDN download returned HTTP 200 and matched byte-for-byte: **27,071 bytes**, **six members**, SHA-256 `0f4d96a2241e6398e038a2bfc121b495847a8be6f7eab46b5c85c44d961b2887`. Every archive member matched the tagged source.

The exact official six-file package was installed after backing up the previous files under `.research/install-backups/release-0.2.0-20261213T015824Z/`. See [the release ledger](releases/0.2.0.json) for the immutable source and artifact identity. The public CurseForge project was accessible but still listed 0.1.0 when checked; the new file's public listing and moderation status were not verified. Upload acceptance and matching CDN bytes do not establish moderation approval. Detailed new fill rendering, final menu arrangement, combat and performance checks remain pending.

## Stable 0.2.1 distribution

Source commit `550db94f63760e9344e56f67f86a62bf33da07aa`, tag **v0.2.1**, is the exact source of [GitHub Release 480051547](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.1). It was published as a regular release (`draft=false`, `prerelease=false`) at `2026-12-13T03:19:11Z`, on **December 12, 2026** in America/Los_Angeles. The published release body matches `docs/release-notes-0.2.1.md`.

The distribution workflow confirmed CurseForge **file 10266387**, project **1868632**, channel **Release**, for Forever **1.60.1**. Its [durable upload receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.1/curseforge-upload-receipt.json) records acceptance. The GitHub archive and HTTP-200 CurseForge CDN download matched byte-for-byte: **27,606 bytes**, **six members**, SHA-256 `d5fa778992bde0ab7a75d44cf0bafa71ef8e9a076f27a94ae171a3bb8c8c8ea7`. Every archive member matched the tagged source. Verification was recorded at `2026-12-13T03:19:56.656729+00:00` in `.research/0.2.1-distribution-verification.json`.

All six official files were installed and byte-verified after checking the prior-file backup under `.research/install-backups/release-0.2.1-20261213T031854Z/`. New-file moderation and public listing status remain unverified; upload acceptance and matching CDN bytes do not establish either. The locally prepared project description includes the new slider, but the live project description has not been updated for 0.2.1. Detailed client appearance, fill rendering, combat and performance checks remain pending. See [the release ledger](releases/0.2.1.json).
