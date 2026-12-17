# OpenMap integration

## Inspected versions

Inspected on 2026-12-11:

- Installed **OpenMap v0.8.18**, Forever TOC interface **16001**.
- [OpenMap source v0.8.18](https://github.com/openmap-world/openmap/tree/v0.8.18),
  commit `c57b2f83c0ed986cc2c2aefb5cff3a64d1e4faee` (also `main` when inspected).
- [Developer API](https://github.com/openmap-world/openmap/blob/v0.8.18/docs/api.md),
  API major **1**, version **7**.
- The installed `API.lua`, `Core.lua`, `Map/Explore.lua`, `Map/Stitch.lua`,
  `Map/Panel.lua`, `Map/WorldMap.lua` and `Data/Forever/Explore.lua` were byte
  identical to this source checkout.

Re-audited on **2026-12-15** for the installed Forever **v0.8.19**, interface
**16001**, and [its source](https://github.com/openmap-world/openmap/tree/bd241ab0569f8c37ac732295188cbb5a3e70d43f)
at commit `bd241ab0569f8c37ac732295188cbb5a3e70d43f`. API major/version remain
**1/7**. Normalized `API.lua`, `Core.lua`, `Map/Explore.lua`, `Map/Stitch.lua`
and `Data/Forever/Explore.lua` are identical to v0.8.18. `Map/Panel.lua` adds
the unrelated `widenForLog` row; native menu layout, sliders, anchors and extension
registration contracts are unchanged. `Map/WorldMap.lua` changes city selection
and zero-size zoom initialization without changing the contracts used here.

The first reported break was the companion's exact v0.8.18 check. Published
**0.2.2** widened that check to a minimum version, but its parser accepted only
three numeric components. It therefore rejected the four-part **v0.8.19.1**
hotfix before examining any actual integration features.

Re-audited on **2026-12-16** against installed Forever **v0.8.19.1** and
[source commit `1d70890763aa555546198888dfd4add5400a4cae`](https://github.com/openmap-world/openmap/tree/1d70890763aa555546198888dfd4add5400a4cae).
Normalized `API.lua`, `Core.lua`, `Map/Explore.lua`, `Map/Stitch.lua`,
`Map/Panel.lua`, `Map/WorldMap.lua` and `Data/Forever/Explore.lua` are identical
to v0.8.19. The installed API remains major **1**, version **7**.

Version **0.2.3** removes release-label checks from both adapters. Compatibility
requires the Forever client, public API major **1** with additive version **7+**,
and the functions and data structures actually used for exploration. Four-part
hotfixes, prerelease labels and absent or differently formatted release metadata
do not decide whether integration can run. OpenMap's
[API documentation](https://github.com/openmap-world/openmap/blob/v0.8.19/docs/api.md)
states that API version increases add functionality, while breaking changes
require a new API major. That API check and the structural/runtime validation
remain in place; the release label itself is not a compatibility contract.

The v0.8.18, v0.8.19 and v0.8.19.1 sources above are the inspected references.
This does not establish that future private internals will be compatible.
CI and release validation exercise all three pinned native exploration/menu
sources, including the actual four-part hotfix identity.
Native smoke fixtures read the source's manifest, or require
`OPENMAP_TEST_VERSION` for the downloaded modules; a manifest/version mismatch
fails instead of silently testing the new source under an old version label.

This is source and offline compatibility validation, **not an in-game test**.
Retail's manifest/data are different and are not a supported target. The companion
requires the Forever client and validates the contracts it uses. A changed API
major or incompatible required exploration contract still requires review and a
compatibility fix. Optional settings integration failures are handled separately.

The optional `tests/upstream.lua` smoke test also executed the installed,
unmodified `Map/Explore.lua` with fictional data through Lua 5.1. All three cases
passed, covering native build/capture order, discovery/pool refresh and native
visibility/toggle rules. See [testing](testing.md#optional-native-source-smoke-test)
for reproduction and the limits of these mocks.

## Public API and native menu placement

The companion uses `OpenMapAPI.RegisterMenuToggle` with a stable owner/id,
`tab = "look"`, and OpenMap's localized `Unexplored areas` section name. Repeated
registration replaces that id; OpenMap supplies the native checkbox and optional
favorite button. Its preference belongs to `OpenMapExplorationDB`, not `OpenMapDB`.

**OpenMap v0.8.18 cannot insert this row into the existing native section through
its public API.** `API.lua`'s `ExtraMenuRows(row)` generates headings for extension
rows, and `Map/Panel.lua`'s local `Rows()` appends them after the native rows. Matching
the section string produces a second `Unexplored areas` heading in the Look tab.
It does not merge the headings. Version **0.1.0-alpha.2** introduced a narrowly scoped,
version-checked menu adapter to place the existing registered checkbox directly
after the native `explore` row. Public registration remains responsible for its
state, native styling, clicks and favorite identity. Version **0.2.0** orders the
section as `explore`, `ext.OpenMapExploration.shadeAreas`,
`ext.OpenMapExploration.hideMarkers`, then the opacity slider.
Version **0.2.1** adds **Area shading opacity** immediately after the shading
checkbox, before marker hiding. The 0.2.0 archive has fixed shading opacity.

`OpenMapMenu.lua` locates only the named `OpenMapMenu` and the menu's checked
checklist/scroll references. It identifies rows by their stable ids (`explore`,
`ext.OpenMapExploration.shadeAreas` and `ext.OpenMapExploration.hideMarkers`),
validates their section headings and rendered geometry, and reflows the existing controls within their native columns.
The adapter reads native row hit heights, so wrapped labels and secondary notes
keep their measured space. It hides an extension heading only if that section is empty after this addon's
rows are moved; other addons' controls remain intact.

The hook runs synchronously when the native checklist layout has completed,
including menu opening, tab changes, checkbox/favorite refreshes and resizing.
It updates checklist/content height, scrollbar range and clamped scroll position.
It does not replace OpenMap's row builders, change its saved menu preferences,
install global iteration hooks, or modify OpenMap's files. If required menu
identities or geometry fail validation, the adapter leaves the ordinary separate
section as the fallback. These private menu and exploration contracts still need
review when upstream changes them; feature checks do not make them
part of OpenMap's public compatibility guarantee.

The public spec also has no description field or slider registration, and does
**not** register a native options-panel entry. The companion wraps the exported
private `worldmap:Options()` factory to add its own independent toggles and
**Area shading opacity** and **Area border opacity** percentage ranges after
`explore` (native order 23.57).
All entries include descriptions. It returns OpenMap's original options
unchanged apart from the addon-owned keys. The menu adapter places a native
WoW slider directly below each corresponding checkbox and includes both heights
in the checked layout and scroll calculations. It hides the sliders on other tabs or
if menu compatibility validation fails; the native options ranges remain the
fallback. No independent settings panel, slash command, or minimap button is
created. When available, `MinimalSliderWithSteppersTemplate` supplies the same
bronze diamond thumb and stepper arrows as OpenMap's existing sliders. The row
matches their icon, fonts, spacing and gold percentage; clients without that
template use the standard WoW slider fallback.

Version **0.2.3** treats the native options factory, menu-toggle registration
and refresh, and options notifications as optional UI integrations. Their absence
or exceptions are contained without disabling otherwise compatible exploration
rendering. Slider refreshes protect native options lookups
and disabled callbacks, so a failing options factory does not break the menu.
Required exploration geometry, ownership, pooling and mouse-focus checks remain
unchanged; failures there still restore native exploration behavior.

The registered **Shade unexplored areas** checkbox is placed immediately below
**Show places to explore**, before **Hide exploration markers**, in the same
section and native options. Its account-wide saved key is
`OpenMapExplorationDB.shadeAreas`, defaulting to `false`. It is independent of
marker hiding and does not change OpenMap's existing **Darken unexplored areas**
terrain setting. The border opacity slider continues to control borders only.

The shading opacity range is `0..1` in `0.01` steps, displayed as `0–100%`, with
the account-wide saved key `OpenMapExplorationDB.shadeOpacity`. Its default is
`0.16` when absent or invalid, preserving the earlier fill appearance. Changes
update existing fill textures immediately without rebuilding polygon geometry.
The slider is disabled when shading or OpenMap's exploration layer is off, or
when the optional shading renderer has failed; it remains independent of marker
hiding. A zero value keeps the fill transparent, including while hovered.

The opacity range is `0..1` in `0.01` steps, displayed as `0–100%`. Its saved key
is `OpenMapExplorationDB.outlineOpacity`, defaulting to `0.4` when absent or
invalid; an explicit valid saved value is retained, including `0.25` from an
earlier development build. The earlier fixed-opacity build saved no opacity
key, so upgrading it receives the new 40% default.
Changing the slider updates idle outlines immediately and refreshes the other
settings representation. It is disabled while marker hiding or OpenMap's
exploration layer is off. Hover opacity remains `0.9` independently of the
slider. OpenMap's own saved preferences remain unchanged.

The smallest upstream settings improvement would be an optional registered
`description` plus `after = "explore"` (or a documented native section id), with
the panel merging matching headings and the options factory explicitly exposing
registered toggles. Merely accepting `section` and `tab` does not provide these
behaviors today.

## Exploration ownership and geometry

The verified implementation is in `Map/Explore.lua`:

1. Each zone owns `MapStitch.PinSet("explore" .. mapID, 3, 2)`.
2. `BuildZone` draws all loops of one unexplored piece through `AddPath`, then
   creates that piece's individual pin through `AddPin`.
3. The returned pin receives `area`, `mapID`, the native `SpotEnter` handler, and
   `GameTooltip_Hide` as its leave handler.
4. Counts use the separate `exploreCount` set, visible below zoom 3. They are not
   individual exploration markers and are never suppressed.

Boundaries are generated by OpenMap from the game's terrain, stored in its own
`Data/Forever/Explore.lua`, and decoded into world-coordinate paths by OpenMap.
Loops can describe disconnected regions **and holes** (see upstream
`tools/map-data/explore.py`, the outline-generation step). Hit testing uses an
even-odd crossing rule across all loops, with an inexpensive overall bounding
check. A rectangular approximation or a union that fills holes is incorrect.

The adapter captures the actual world-coordinate path tables supplied to
`AddPath` and associates them with the next individual exploration pin in that
set. It neither decodes nor distributes the exploration database nor creates
outlines. The 0.2.0 outline styling keeps the native path, thickness and
frame, using gray at the saved opacity (default alpha `0.4`) when idle and the
native gold at alpha `0.9` for the hovered area. The existing `hideMarkers`
preference controls this styling together with marker suppression and area
tooltips; `outlineOpacity` adjusts only the idle style.
Pins without an outline (for example some indoor-only exploration pieces) retain
their native behavior because there is no geographical hover region to transfer.

In the audited `Map/Stitch.lua`, `AddPath` returns nothing and appends one native
Line region per consecutive point pair to `set.lines`. The adapter captures and
checks that appended range, associating all loops and their lines with the next
pin. It checks `GetVertexColor`/`SetVertexColor` and saves each line's native RGBA
before styling. The complete captured batch is validated before suppression or
restyling. Outline styling changes only existing exploration lines; counts and unrelated sets do
not participate. Vertex color carries the opacity, avoiding a persistent region
alpha multiplier on pooled lines. Native RGBA is restored when the setting turns
off, on a contract failure, and before native clearing pools the lines. The new
appearance still requires a client visual check.

## Optional polygon fill

`OpenMapShade.lua` decomposes the captured paths into horizontal trapezoids with
one even/odd sweep across all loops. Concavities, enclosed holes and disconnected
islands keep the same meaning as geographical hover. The fill is dark gray
`(0.1, 0.1, 0.1)` at the saved shading opacity while idle, and gold
`(1, 0.82, 0.25)` at `min(1, opacity * 1.25)` during the existing area-hover
highlight. Defaults preserve idle alpha `0.16` and hover alpha `0.20`. With marker hiding off, shading still works while
native dots and their interactions remain available.

The optional renderer checks `MapStitch.Root`, `Size`, `NewFrame`, `PlaceWorld`,
`UnplaceWorld`, numeric `artTop` and the texture's `SetVertexOffset` contract.
Its mouse-disabled frame is a child of the scaled world root at `artTop`, above
map art and below native icons and exploration borders. `PlaceWorld` positions
each trapezoid's bounds; vertex offsets shape it in the same world units. Native
root scaling and rehosting therefore keep it aligned through zoom and combat
view changes without tessellating every frame.

Fill geometry is created only when requested for a visible outlined region.
Native **Show places to explore**, set visibility and zoom remain authoritative;
discoveries and native set clearing release the corresponding fill. Hidden
textures are unplaced and have their anchors cleared; textures are reused from
the companion's pool. Shading contract failures clear and disable the optional
fill while leaving marker and boundary behavior available.

The audited native dataset contains 548 outlined regions, with a median of six
trapezoids and a maximum of 53 per region. None has a proper edge crossing, so
bands at the unique vertex heights cover the exact source geometry. These are
offline source figures, not client performance measurements; visual seams,
clipping and combat rendering still require the manual matrix.

## Narrow private compatibility layer

These exported internals are **not** promised by `OpenMapAPI`:

| Contract | Why it is needed |
| --- | --- |
| `_G.OpenMap:GetModule("worldmap")`, `OpenMap.MapStitch` | Reach the audited exploration renderer, not unrelated addons |
| `MapStitch.PinSet`, `GetPinSet` | Identify exploration sets by ownership and exact map id; never by texture/color |
| `MapStitch.AddPath`, `AddPin` | Observe actual rendered polygons, appended Line ranges and their corresponding native pin |
| `MapStitch.ClearPinSet` | Release geometry and restore native pin/line state before pooling/reuse |
| `MapStitch.viewHooks` | Synchronize immediately after native exploration's view update |
| `worldmap.RefreshExplore` | Synchronize after discovery/settings refresh |
| Set `pins`, `lines`, `frame`, `on`, `shownNow` | Honor native exploration visibility/zoom and lifetime |
| Native Line `GetVertexColor`, `SetVertexColor` and ordered membership in `set.lines` | Save and restore native RGBA while styling only the captured exploration boundaries |
| `MapStitch.Root`, `Size`, `NewFrame`, `PlaceWorld`, `UnplaceWorld`, `artTop`; native Texture `SetVertexOffset` | Place optional polygon fills in the scaled map layer and clean them up without intercepting input |
| Pin `area`, `mapID`, scripts, alpha/mouse state | Transfer native tooltip behavior and reversibly suppress only the individual pin |
| `worldmap:Options()`, `NotifyOptions` | Add the companion's toggles and opacity ranges to OpenMap's existing fallback options |
| `worldmap:SetupPanel()`, named `OpenMapMenu`, native checklist `heads`/`boxes`, row ids and measured hit heights | Place the companion's marker and shading checkboxes and their opacity sliders beside native exploration |
| Native checklist height and scroll-frame completion calls, content frame and scrollbar | Reapply checked placement after native layout changes and keep scrolling accurate |
| `IsPainting`, `IsSketching`, `PinMode`, `OwnCanvas`, `instanceWorldHidden` | Yield to drawing, placement, combat view, and instance overlays |

Wrappers preserve original calls and returns. The integration records native
state before suppression, restores it when disabled, and releases records when
the native set clears. Initialization validates the dependency, API major/version
and required exploration functions before enabling suppression. A required exploration contract failure turns off
companion behavior and restores the tracked native pins and outline colors, rather than leaving a
partially modified exploration layer. There is no source-file patch, debug
upvalue access, replacement exploration database, or frame enumeration by icon
appearance.

`AddPin` returns before `BuildZone` assigns its new `area`/`mapID` and tooltip
scripts; therefore capture occurs first, and suppression/validation happens only
after the native build finishes. Pools belong to each set. A returned pooled pin
must never retain a previous region's tooltip or suppression state. Lines are
also pooled per set: native `AddPath` resets vertex color and thickness when
reusing one, while the companion restores its saved color before the pool clear.

## Native tooltip and interaction priority

The original `SpotEnter(pin)` supplies the area name through `C_Map.GetAreaInfo`
and delegates achievement title/progress to native `ProgressLine`. Its verified
input contract uses only `area`, `mapID`, and the passed frame as a tooltip owner.
The companion invokes this original handler with a one-unit, mouse-disabled
proxy frame carrying those native fields. The proxy is anchored at the cursor
using `GetCursorPosition()` divided by `UIParent:GetEffectiveScale()`. This keeps
the tooltip visible even when the old dot's own culling cell is outside the view.
The original dot has alpha zero and mouse interaction disabled while transferred;
its saved alpha and mouse state are restored when the companion setting is off.
No tooltip calculation or rendered text is cached. Native exploration events
clear/rebuild regions, invalidating an active tooltip as needed.

Cursor world positions come from `OpenMapAPI.CursorPosition()`. It uses the same
stitched transform as OpenMap and checks the visible map/scroll container.
`OpenMap_ViewChanged` is deliberately throttled by OpenMap (0.15 seconds); exact
render synchronization uses the audited internal view hook instead. No large
mouse-catching region is created, and the companion handles no map clicks,
drags, wheel input, or protected UI operations.

Native map interactions remain first. The adapter yields to another tooltip
owner, interactive icons/controls, held mouse buttons, painting/sketching and pin
placement, returning the previously hovered boundary to its idle style. Tooltip
cleanup checks ownership of the inert proxy and never hides
another element's tooltip. The usual surface is identified by the map's existing
`IsCanvasMouseFocus()` method. The combat map's own interactive surface is the
parent of the canvas returned by `worldmap.OwnCanvas()`; only that exact focused
frame is accepted. Native group pins need care because their frames cover the
canvas. OpenMap uses `GetMouseOverUnits()` for actual unit hits and a separate
mouse-disabled UnitPositionFrame for combat groups (`Map/Nav.lua`). Those native
tooltips retain priority through the other-owner check; the companion does not
treat a whole group frame as an exploration marker or change its interaction.

The map's own set visibility remains authoritative for neighboring zones and
zoom. An individual pin's culling cell is not a region boundary: the cursor can
be inside a visible polygon when its old dot would be outside that cell. Geometry
is retained only for currently built exploration sets and released on their
native eviction; hover work is restricted to visible sets and bounding checks.

## Discovery lifecycle

OpenMap handles `MAP_EXPLORATION_UPDATED`, `ZONE_CHANGED`,
`ZONE_CHANGED_NEW_AREA`, and `ACHIEVEMENT_EARNED`, and its own
`MapStitch.exploredHooks`. It refreshes immediately while the map is open or
defers until its next opening. `RefreshExplore` rebuilds changed zones, and
`ClearPinSet` invalidates their transferred hover regions. The companion reuses
that state machine rather than independently tracking discovery.

## Audit hashes

SHA-256 of the installed audited files (2026-12-11):

```text
API.lua                     6faac44e93463091b2a03e66821f75ffc6ae60959a64fe38eebe72cf782f5eb1
Core.lua                    322f16f12cba02376a0d7cfcbdc26e85a53f09ba5352ed26b9144377fa58face
Map/Explore.lua             ffaf7621ced8e2a1fe79d563244f96ca1ad496ec8cf4769d94d401c068c81076
Map/Stitch.lua              a87231e586f269c973844d369c9be7b76a653b50e94d6fe7e845c6a375591fe0
Map/Panel.lua               f1076f56448757f6bd5395f1b6828dcf751ee7c2e68d454c64cde21aba6ea96d
Map/WorldMap.lua            dc700b8777b89930d13184c8e577450797c1cc808eb7cca7f99d00377ef69ed0
Data/Forever/Explore.lua    e3688eea0d8fa40c14a61dc3e6d4dbfd3cbbb7c836aad3efc100a0b06037b3cf
OpenMap.toc                 7de1b3548bc9b4060714e59fa23290be01978faf3586cca56e3b05837beafe91
```

OpenMap's code is MIT-licensed; this companion's own code is GPL-3.0. No OpenMap
source, map data, texture, or artwork is included in the distribution. The native
path capture is runtime interoperability, not a redistributed map dataset.
