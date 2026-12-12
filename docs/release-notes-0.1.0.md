# OpenMap Exploration 0.1.0

The first stable release for **World of Warcraft: Forever 1.60.1**, requiring **OpenMap v0.8.18**.

- Hide individual exploration dots while preserving OpenMap's existing outlines and zoomed-out exploration counts.
- Hover inside the actual outlined area for OpenMap's original location and achievement-progress tooltip.
- Find the saved **Hide exploration markers** toggle directly below **Show places to explore** in the existing **Unexplored areas** section. It starts enabled; disabling it immediately restores native markers and their tooltips.
- Preserve native markers for entries without an outline and retain ordinary behavior on unsupported OpenMap versions.
- Publish validated Forever ZIPs and checksums through GitHub Releases with automatic CurseForge upload and durable upload receipts.

This release promotes the runtime confirmed in the client's alpha check to the **Release** channel for CurseForge client distribution. The broader manual compatibility, combat and performance matrix remains documented in [the testing guide](https://github.com/brandonhenness/OpenMapExploration/blob/main/docs/testing.md).

Install OpenMap separately. The archive contains only this companion's three Lua files, manifest and GPL-3.0 license; no OpenMap files or assets are included.
