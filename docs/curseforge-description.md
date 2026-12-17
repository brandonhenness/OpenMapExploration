# OpenMap Exploration

Explore the outlined area, without another yellow dot on the map.

**OpenMap Exploration** is a small companion addon for **World of Warcraft: Forever**. It hides OpenMap's individual yellow exploration markers and shows their original location and achievement-progress tooltip when you hover inside the unexplored area instead. Quieter borders and optional translucent shading help distinguish unexplored areas from player and party markers.

## Features

- Hover within the actual exploration boundaries, including irregular shapes.
- Gray borders default to 40% opacity and highlight gold when hovered.
- Adjust **Area border opacity** with a saved 0–100% slider that matches OpenMap's native controls.
- Enable **Shade unexplored areas** for a subtle fill inside the outlines. Holes and gaps remain clear; shading starts off.
- Adjust **Area shading opacity** separately from borders with a saved native-style 0–100% slider, defaulting to 16%. Changes apply immediately; 0% remains transparent even when hovered.
- Keep OpenMap's original location names, achievement progress and zoomed-out exploration summaries.
- Turn **Hide exploration markers** off to immediately restore native dots, their tooltips and original border styling. Shading can remain enabled independently.
- Account-wide settings, without a separate window, minimap button or exploration database.

## Required addon

Install the **Forever version of [OpenMap](https://www.curseforge.com/wow/addons/openmap)** separately. Version **0.2.3** supports Forever interface **16001** with OpenMap API major 1, API version 7 or newer, and the required integration features. The v0.8.18, v0.8.19 and v0.8.19.1 sources have been inspected and tested. Compatibility uses those APIs and features rather than parsing the release label, so four-part hotfix numbers no longer disable the companion. Changes to OpenMap's private internals can still require a compatibility fix; required integration failures restore native OpenMap behavior.

## How to use

1. Install OpenMap Exploration alongside OpenMap, then restart WoW or reload after updating.
2. Open OpenMap's menu and select **Look > Unexplored areas**.
3. Enable OpenMap's **Show places to explore**.
4. **Shade unexplored areas** sits directly below it. Enable this optional fill if desired.
5. Adjust **Area shading opacity** directly below the shading checkbox. It defaults to 16%, applies immediately in 1% steps, and works independently of marker hiding and border opacity. Hovering uses a gold fill at 1.25 times the chosen opacity, capped at 100%; 0% stays transparent.
6. **Hide exploration markers** follows and starts enabled. Hover inside an outlined area for the native exploration tooltip and gold highlight.
7. Adjust **Area border opacity** beneath that checkbox. It defaults to 40% and applies immediately; existing saved values are retained.

All four preferences persist across sessions and characters and are also available when OpenMap's native options integration is supported. Optional menu or settings failures do not disable otherwise compatible map rendering. Polygon shading follows exploration visibility and disappears when an area is discovered. OpenMap's **Darken unexplored areas** terrain effect is a separate setting.

## Compatibility and reporting

A few native exploration entries, such as indoor-only locations, have no outline. Those retain their original markers because there is no area to hover over. Exploration information appears only while OpenMap's exploration layer is visible, and other map controls and tooltips take priority.

Earlier builds received limited client checks, including setting placement and opacity adjustment. Geometry checks cover all 548 native outlined regions, but detailed new fill rendering, combat and performance checks remain pending. See the [testing guide](https://github.com/brandonhenness/OpenMapExploration/blob/main/docs/testing.md).

Report issues on [GitHub](https://github.com/brandonhenness/OpenMapExploration/issues). Include the Forever client, OpenMap and companion versions, zone, settings, other map addons, reproduction steps and the first Lua error if any.

## License and attribution

GNU GPL v3. Independently maintained; this is not an official OpenMap product. OpenMap is maintained and distributed separately by its contributors. This addon does not include OpenMap source, map data, textures or artwork.
