# OpenMap Exploration 0.2.0

Quieter exploration borders and optional polygon shading for **World of Warcraft: Forever 1.60.1**, requiring **OpenMap v0.8.18**.

- Exploration borders use gray at **40% opacity** by default and highlight gold when hovered.
- Adjust **Area border opacity** from 0–100% in 1% steps with the same native slider style, arrows and percentage display as OpenMap's other controls. Changes apply immediately and are saved account-wide; existing saved opacity values are retained.
- Enable **Shade unexplored areas** for a subtle translucent fill inside the actual exploration boundaries. Concave edges, holes and disconnected islands retain their shape. The selected fill highlights gold during area hover, and discovered areas release their fill.
- Find the settings in **Look > Unexplored areas**, in this order: **Show places to explore → Shade unexplored areas → Hide exploration markers → Area border opacity**. The same order is used in native options.
- Shading starts off and works independently of marker hiding. **Hide exploration markers** remains enabled by default; turning it off immediately restores native dots, dot tooltips and outline styling.
- Preserve native location names, achievement progress, zoomed-out summaries and markers for entries without an outline. Unsupported OpenMap versions retain their original behavior.

Offline validation covers polygon geometry, visibility, discovery, pooling, failure cleanup, native menu layout and packaging. All **548 native outlined regions** passed **526,628 membership samples** against the same polygon hit testing used for hover. Earlier client checks confirmed the addon and opacity adjustment; detailed new fill rendering, final menu arrangement, combat and performance checks remain pending in [the testing guide](https://github.com/brandonhenness/OpenMapExploration/blob/main/docs/testing.md).

Install OpenMap separately. The six-file archive contains this companion's four Lua modules, manifest and GPL-3.0 license; no OpenMap source, map data, textures or artwork are included.
