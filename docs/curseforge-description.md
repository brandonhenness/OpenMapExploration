# OpenMap Exploration

Explore the outlined area, without another yellow dot on the map.

**OpenMap Exploration** is a small companion addon for **World of Warcraft: Forever**. It hides OpenMap's individual yellow exploration markers and shows their original location and achievement-progress tooltip when you hover inside the existing unexplored area instead.

## Features

- Hover within the actual exploration boundaries, including irregular shapes.
- Keep OpenMap's existing outlines and zoomed-out exploration summaries.
- One saved **Hide exploration markers** setting, enabled by default.
- Turn the setting off to immediately restore OpenMap's original markers and marker tooltips.
- No separate window, minimap button, exploration database or additional map overlay.

## Required addon

Install the **Forever version of [OpenMap](https://www.curseforge.com/wow/addons/openmap)** separately. Version **0.1.0** supports **OpenMap v0.8.18** and Forever interface **16001**. Other OpenMap releases retain their original exploration behavior until compatibility has been reviewed.

## How to use

1. Install OpenMap Exploration alongside OpenMap, then restart WoW or reload after updating.
2. Open OpenMap's menu and select **Look > Unexplored areas**.
3. Enable OpenMap's **Show places to explore**.
4. **Hide exploration markers** appears immediately below it and starts enabled. Hover inside an outlined unexplored area to see its original exploration tooltip.

The setting persists across sessions. Disable it to restore the dots immediately. Disabling or uninstalling the companion and reloading also restores ordinary OpenMap behavior.

## Compatibility and reporting

A few native exploration entries, such as indoor-only locations, have no outline. Those retain their original markers because there is no area to hover over. Exploration information appears only while OpenMap's exploration layer is visible, and other map controls and tooltips take priority.

The current build received a limited in-game check, including the setting placement; wider compatibility, combat and performance testing remains in progress.

Report issues on [GitHub](https://github.com/brandonhenness/OpenMapExploration/issues). Include the Forever client, OpenMap and companion versions, zone, other map addons, reproduction steps and the first Lua error if any.

## License and attribution

GNU GPL v3. Independently maintained; this is not an official OpenMap product. OpenMap is maintained and distributed separately by its contributors. This addon does not include OpenMap source, map data, textures or artwork.
