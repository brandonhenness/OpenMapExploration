# OpenMap Exploration

**Explore the outlined area, without another yellow dot on the map.**

A small, independent companion to [OpenMap](https://www.curseforge.com/wow/addons/openmap) for **World of Warcraft: Forever**. It hides OpenMap's individual exploration markers and lets you hover inside their existing outlines for the same location and achievement-progress tooltip. This makes unexplored places easier to distinguish from friendly players and party members.

**Version:** **[0.1.0](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.1.0)** is published on GitHub for Forever interface `16001` and OpenMap **v0.8.18**. The same ZIP was uploaded automatically to CurseForge as stable **Release** file **10234952**, currently **Under Review** while the new project awaits moderator approval. The user confirmed the addon and revised menu placement in a limited client smoke check; the wider testing matrix remains pending.

## Features

- One saved, account-wide **Hide exploration markers** setting, enabled by default.
- Hover inside the actual native exploration polygons, including irregular boundaries.
- OpenMap's existing outlines, location names, achievement progress and zoomed-out counts.
- Immediate restoration of native markers and marker tooltips when the setting is disabled.
- No separate window, minimap button, slash command, map data or additional dependency.

## Install and use

1. Install the Forever build of **OpenMap v0.8.18** separately.
2. Download the Forever ZIP from [GitHub Releases](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.1.0), then extract it into `_forever_/Interface/AddOns/`. The manifest must be at `OpenMapExploration/OpenMapExploration.toc`. The CurseForge project listing becomes available after moderator approval.
3. Restart the client and enable **OpenMap Exploration** at character selection.
4. In OpenMap's menu, open **Look > Unexplored areas** and enable OpenMap's **Show places to explore**.
5. Find **Hide exploration markers** immediately below **Show places to explore** in that same section. It starts enabled. Hover inside an outlined unexplored area; turn the setting off to restore the yellow dots.

The setting is also added beside **Show places to explore** in OpenMap's existing native options. Preferences are saved in this addon's `OpenMapExplorationDB`; OpenMap's saved preferences are unchanged. Disable or uninstall the companion and reload to return to ordinary OpenMap behavior.

## Compatibility and limitations

The installed Forever **v0.8.18** source was inspected against the current upstream source. The companion uses the public cursor, visibility and menu APIs plus version-checked adapters for exploration paths, marker pooling, menu placement and the native options table. Unsupported OpenMap releases keep their original exploration behavior. See the [verified integration contract](docs/openmap-integration.md).

**Settings placement:** OpenMap's current `RegisterMenuToggle` API creates an additional heading even when its section text matches a native heading. On the audited release, the companion moves its native checkbox beneath **Show places to explore** after OpenMap lays out the menu, removes its empty duplicate heading, and updates the content scroll range. This uses checked private menu contracts; if those contracts do not match, it leaves OpenMap's ordinary separate-section layout intact. Registering a menu toggle also does not add native options automatically; that integration is handled separately. The public menu API does not expose a description for its checkbox. The full description appears in native options.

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

The companion's project is [OpenMap Exploration on CurseForge](https://www.curseforge.com/wow/addons/openmap-exploration), project **1868632**. Stable file **10234952** is uploaded and **Under Review**; the owner can inspect its [file receipt](https://authors.curseforge.com/#/projects/1868632/files/10234952). GitHub release automation is configured and the stable distribution workflow completed successfully. [OpenMap's CurseForge page](https://www.curseforge.com/wow/addons/openmap) is the dependency.

When reporting a bug, include the Forever interface/build, OpenMap and companion versions, locale, zone, zoom level, whether both settings are enabled, other map addons, reproducible steps and the first Lua error if any. Attach an actual screenshot where it helps. See the [testing guide](docs/testing.md) for expected behavior.

## License and attribution

[GNU GPL v3](LICENSE). OpenMap Exploration is independently maintained and is not an official OpenMap product. [OpenMap](https://github.com/openmap-world/openmap) is maintained by its contributors and distributed separately under its own license. This package contains no OpenMap source, map data, textures or artwork. Questie Zone Completion supplied the engineering and release-tooling baseline; it is not a runtime dependency.
