# OpenMap Exploration

**Explore the outlined area, without another yellow dot on the map.**

A small, independent companion to [OpenMap](https://www.curseforge.com/wow/addons/openmap) for **World of Warcraft: Forever**. It hides OpenMap's individual exploration markers and lets you hover inside their existing outlines for the same location and achievement-progress tooltip. This makes unexplored places easier to distinguish from friendly players and party members.

**Version:** **[0.2.0](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.0)** is published for Forever interface `16001` and **OpenMap v0.8.18**. The same ZIP is publicly listed on [CurseForge as Release file 10265319](https://www.curseforge.com/wow/addons/openmap-exploration/files/10265319) for **1.60.1**, with its identity confirmed by the [durable upload receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.0/curseforge-upload-receipt.json). The public project description includes the 0.2.0 features and setting order.

Version 0.2.0 adds quieter gray boundaries at 40% opacity by default, a native-style **Area border opacity** slider, gold hover highlighting and optional translucent polygon shading. The user confirmed the earlier addon and opacity adjustment in limited client checks; the new fill and final menu arrangement still need the [manual client checks](docs/testing.md).

## Features

- Saved, account-wide **Hide exploration markers** and **Area border opacity** settings; marker hiding starts enabled and opacity defaults to 40%.
- Optional **Shade unexplored areas**, off by default, fills unexplored polygons without covering holes or gaps between them.
- Hover inside the actual native exploration polygons, including irregular boundaries.
- OpenMap's existing outline geometry, location names, achievement progress and zoomed-out counts, with quieter boundaries and a gold hover highlight.
- Immediate restoration of native markers, marker tooltips and outline styling when the setting is disabled.
- No separate window, minimap button, slash command, map data or additional dependency.

## Install and use

1. Install the Forever build of **OpenMap v0.8.18** separately.
2. Download the Forever ZIP from [GitHub Releases](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.0), then extract it into `_forever_/Interface/AddOns/`. The manifest must be at `OpenMapExploration/OpenMapExploration.toc`.
3. Restart the client and enable **OpenMap Exploration** at character selection.
4. In OpenMap's menu, open **Look > Unexplored areas** and enable OpenMap's **Show places to explore**.
5. **Shade unexplored areas** sits directly below **Show places to explore**. It starts off; enable it for a subtle dark gray fill inside the achievement outlines. Holes and gaps stay clear, and the fill disappears as areas are discovered. It also works with native markers visible. OpenMap's existing **Darken unexplored areas** setting controls terrain shading separately.
6. **Hide exploration markers** follows the shading checkbox and starts enabled. Hover inside an outlined area for its original tooltip and gold highlight; disabling it restores yellow dots and native outline styling. When shading is enabled, the selected fill also highlights gold during area hover.
7. Adjust **Area border opacity** directly beneath **Hide exploration markers**. The native-style slider controls idle borders from 0–100%, defaults to 40%, and applies changes immediately. Hover borders stay at 90% opacity. The slider is disabled while **Show places to explore** or **Hide exploration markers** is off.

All three settings are also added beside **Show places to explore** in OpenMap's existing native options. Preferences are saved in this addon's `OpenMapExplorationDB`; OpenMap's saved preferences are unchanged. Opacity starts at 40% when no value is saved; explicit saved values, including 25% from the earlier development build, are retained. Shading starts off when no preference is saved. Disable or uninstall the companion and reload to return to ordinary OpenMap behavior.

## Compatibility and limitations

The installed Forever **v0.8.18** source was inspected against the current upstream source. The companion uses the public cursor, visibility and menu APIs plus version-checked adapters for exploration paths, marker pooling, menu placement and the native options table. Unsupported OpenMap releases keep their original exploration behavior. See the [verified integration contract](docs/openmap-integration.md).

**Settings placement:** OpenMap's current `RegisterMenuToggle` API creates an additional heading even when its section text matches a native heading. On the audited release, the companion places **Shade unexplored areas** directly beneath **Show places to explore**, followed by **Hide exploration markers** and **Area border opacity**, removes empty duplicate headings, and updates the content scroll range. The slider uses the client's native control and matching OpenMap icon, fonts, spacing and gold percentage, with a standard WoW fallback when the template is unavailable. It sits beneath the marker-hiding checkbox because the public menu API supports toggles only. These use checked private menu contracts; if those contracts do not match, the ordinary separate-section checkbox layout remains and opacity can still be changed in native options. Registering a menu toggle also does not add native options automatically; that integration is handled separately. The public menu API does not expose a description for its checkbox. The full description appears in native options.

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

The companion's project is [OpenMap Exploration on CurseForge](https://www.curseforge.com/wow/addons/openmap-exploration), project **1868632**. Version 0.2.0 is uploaded as **Release file 10265319**; see [its release ledger](docs/releases/0.2.0.json) for the source tag, checksum and confirmed receipt. The GitHub and CurseForge CDN downloads were verified byte-identical. The public project was accessible but still listed 0.1.0 when checked, so the new file's public listing remains unconfirmed. [OpenMap's CurseForge page](https://www.curseforge.com/wow/addons/openmap) is the dependency.

When reporting a bug, include the Forever interface/build, OpenMap and companion versions, locale, zone, zoom level, the three companion settings, other map addons, reproducible steps and the first Lua error if any. Attach an actual screenshot where it helps. See the [testing guide](docs/testing.md) for expected behavior.

## License and attribution

[GNU GPL v3](LICENSE). OpenMap Exploration is independently maintained and is not an official OpenMap product. [OpenMap](https://github.com/openmap-world/openmap) is maintained by its contributors and distributed separately under its own license. This package contains no OpenMap source, map data, textures or artwork. Questie Zone Completion supplied the engineering and release-tooling baseline; it is not a runtime dependency.
