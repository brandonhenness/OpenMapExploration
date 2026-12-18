# OpenMap Exploration

<img src="branding/openmap-exploration-logo-v2.png" alt="OpenMap Exploration logo" width="160" />

**Explore the outlined area, without another yellow dot on the map.**

A small, independent companion to [OpenMap](https://www.curseforge.com/wow/addons/openmap) for **World of Warcraft: Forever**. It hides OpenMap's individual exploration markers and lets you hover inside their existing outlines for the same location and achievement-progress tooltip. This makes unexplored places easier to distinguish from friendly players and party members.

**Version:** **[0.2.3](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.3)** is published for Forever interface `16001`, requiring compatible OpenMap API major 1/version 7+ and the integration features used by this companion. CurseForge accepted the same ZIP as **Release file 10375709** for **1.60.1**, confirmed by the [durable upload receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.3/curseforge-upload-receipt.json). GitHub and CurseForge CDN downloads match byte-for-byte; the new file's public listing and moderation status remain unverified.

Version **0.2.3** restores compatibility with **OpenMap v0.8.19.1**. Companion **0.2.2** accepts only three-part release numbers, so it rejects that four-part hotfix even though the integration code is unchanged. The fix removes release-label checks and uses the API and required features to decide compatibility. Optional settings failures are isolated from map rendering, and saved preferences are retained.

Version 0.2.0 adds quieter gray boundaries at 40% opacity by default, a native-style **Area border opacity** slider, gold hover highlighting and optional translucent polygon shading. The user confirmed the earlier addon and opacity adjustment in limited client checks; the new fill and final menu arrangement still need the [manual client checks](docs/testing.md).

Version 0.2.1 adds a separate **Area shading opacity** slider, defaulting to 16%, with immediate adjustments independent of border opacity. It preserves the earlier fill appearance at the default setting. The published 0.2.0 ZIP has fixed shading opacity.

## Features

- Saved, account-wide **Hide exploration markers** and **Area border opacity** settings; marker hiding starts enabled and opacity defaults to 40%.
- Optional **Shade unexplored areas**, off by default, fills unexplored polygons without covering holes or gaps between them. A separate saved **Area shading opacity** slider defaults to 16%.
- Hover inside the actual native exploration polygons, including irregular boundaries.
- OpenMap's existing outline geometry, location names, achievement progress and zoomed-out counts, with quieter boundaries and a gold hover highlight.
- Immediate restoration of native markers, marker tooltips and outline styling when the setting is disabled.
- No separate window, minimap button, slash command, map data or additional dependency.

## Install and use

1. Install the Forever build of **OpenMap** separately, with API major 1, API version 7+, and the required integration features. Version 0.2.3 supports the inspected v0.8.18, v0.8.19 and v0.8.19.1 sources.
2. Download the Forever ZIP from [GitHub Releases](https://github.com/brandonhenness/OpenMapExploration/releases), then extract it into `_forever_/Interface/AddOns/`. The manifest must be at `OpenMapExploration/OpenMapExploration.toc`.
3. Restart the client and enable **OpenMap Exploration** at character selection.
4. In OpenMap's menu, open **Look > Unexplored areas** and enable OpenMap's **Show places to explore**.
5. **Shade unexplored areas** sits directly below **Show places to explore**. It starts off; enable it for a subtle dark gray fill inside the achievement outlines. Holes and gaps stay clear, and the fill disappears as areas are discovered. It also works with native markers visible. OpenMap's existing **Darken unexplored areas** setting controls terrain shading separately.
6. Adjust **Area shading opacity** directly below the shading checkbox. It controls the fill independently from borders, from 0–100% in 1% steps, and defaults to 16%. Changes apply immediately. Hovering makes the fill gold and increases its opacity by a quarter, capped at 100%; a value of 0% keeps it transparent. The slider is disabled while shading or **Show places to explore** is off.
7. **Hide exploration markers** follows the shading slider and starts enabled. Hover inside an outlined area for its original tooltip and gold highlight; disabling it restores yellow dots and native outline styling. When shading is enabled, the selected fill also highlights gold during area hover.
8. Adjust **Area border opacity** directly beneath **Hide exploration markers**. The native-style slider controls idle borders from 0–100%, defaults to 40%, and applies changes immediately. Hover borders stay at 90% opacity. The slider is disabled while **Show places to explore** or **Hide exploration markers** is off.

All four settings are also added beside **Show places to explore** when OpenMap's native options integration is available. Preferences are saved account-wide in this addon's `OpenMapExplorationDB`; OpenMap's saved preferences are unchanged. Border opacity starts at 40% when no value is saved; explicit saved values, including 25% from the earlier development build, are retained. Shading starts off and its opacity defaults to 16% when no preference is saved. Disable or uninstall the companion and reload to return to ordinary OpenMap behavior.

## Compatibility and limitations

Forever **v0.8.18, v0.8.19 and v0.8.19.1** sources have been inspected and tested. Version **0.2.3** checks API major 1, API version 7+, and the exploration features it uses, independently of the release label's format. Missing or failing menu and settings integrations no longer disable otherwise compatible map rendering. Required exploration contract failures still restore native OpenMap behavior. Future changes to OpenMap's private internals can still require a compatibility fix. See the [integration contract](docs/openmap-integration.md) for the inspected sources and checks.

**Settings placement:** OpenMap's current `RegisterMenuToggle` API creates an additional heading even when its section text matches a native heading. On the audited releases, the companion places **Shade unexplored areas** directly beneath **Show places to explore**, followed by **Area shading opacity**, **Hide exploration markers** and **Area border opacity**, removes empty duplicate headings, and updates the content scroll range. Both sliders use the client's native control and matching OpenMap icons, fonts, spacing and gold percentages, with a standard WoW fallback when the template is unavailable. Their placement uses checked private menu contracts because the public menu API supports toggles only; if those contracts do not match, the ordinary separate-section checkbox layout remains when available, and native options provide another settings path when supported. Version 0.2.3 isolates failures in these optional settings paths while retaining saved preferences and map features. Registering a menu toggle does not add native options automatically; that integration is handled separately. The public menu API does not expose a description for its checkbox. The full description appears in native options.

Exploration tooltips are active only while OpenMap's exploration layer and stitched map are visible. A few native exploration entries have no outline, such as indoor-only locations; those retain their original dots because no geographical hover region is available. Other map controls and tooltips take priority. Client rendering, tooltip placement, combat behavior and performance still require the [manual test matrix](docs/testing.md); automated tests are not proof of these in-game results.

Genuine before-and-after screenshots will be added after client testing. No simulated screenshots are presented as gameplay.

## Development and reporting

From the repository root, using Lua 5.1 and Python 3.10+:

```sh
lua tests/run.lua
python -m unittest discover -s tests -p 'test_*.py' -v
python tools/package.py --output dist/OpenMapExploration-dev-forever.zip
```

Branch and pull-request CI validates Lua, behavior, manifest and ZIP contents. Version tags and newly published GitHub Releases use the release workflow, which verifies the exact archive before uploading to CurseForge and records the confirmed file ID. Publication is gated on repository configuration; see [release setup and recovery](docs/releasing.md).

Source and bug reports: [brandonhenness/OpenMapExploration on GitHub](https://github.com/brandonhenness/OpenMapExploration).

The companion's project is [OpenMap Exploration on CurseForge](https://www.curseforge.com/wow/addons/openmap-exploration), project **1868632**. See the [0.2.3 release ledger](docs/releases/0.2.3.json) for the source tag, checksum and accepted upload. The earlier 0.2.0 file was verified publicly listed. The current description is prepared in [docs/curseforge-description.md](docs/curseforge-description.md); its publication to the live project description remains pending. [OpenMap's CurseForge page](https://www.curseforge.com/wow/addons/openmap) is the dependency.

When reporting a bug, include the Forever interface/build, OpenMap and companion versions, locale, zone, zoom level, the companion settings, other map addons, reproducible steps and the first Lua error if any. Attach an actual screenshot where it helps. See the [testing guide](docs/testing.md) for expected behavior.

## License and attribution

[GNU GPL v3](LICENSE). OpenMap Exploration is independently maintained and is not an official OpenMap product. [OpenMap](https://github.com/openmap-world/openmap) is maintained by its contributors and distributed separately under its own license. This package contains no OpenMap source, map data, textures or artwork. Questie Zone Completion supplied the engineering and release-tooling baseline; it is not a runtime dependency.
