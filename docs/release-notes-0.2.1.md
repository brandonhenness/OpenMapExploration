# OpenMap Exploration 0.2.1

Control unexplored-area fill opacity separately from borders in **World of Warcraft: Forever 1.60.1**, requiring **OpenMap v0.8.18**.

- Add a saved **Area shading opacity** slider directly below **Shade unexplored areas** in **Look > Unexplored areas** and native options. It matches OpenMap's native sliders and adjusts the fill immediately from **0–100% in 1% steps**.
- Default shading opacity to **16%**, preserving the earlier fill appearance. The preference is account-wide and independent of border opacity and marker hiding.
- Keep the hovered fill gold at **1.25 times** the chosen opacity, capped at 100%. A 0% setting remains transparent during hover.
- Keep shading off by default and border opacity at its existing 40% default. Existing saved border settings are retained.

The menu order is **Show places to explore → Shade unexplored areas → Area shading opacity → Hide exploration markers → Area border opacity**.

Validation passed **120 Lua tests and 31 Python tests**, Lua 5.1 compilation of all **10 Lua files**, and runtime ZIP checks. Tests cover live opacity changes without rebuilding geometry, native and fallback sliders, disabled states, wrapping and scrolling. Client appearance, detailed fill rendering, combat and performance checks remain pending in [the testing guide](https://github.com/brandonhenness/OpenMapExploration/blob/main/docs/testing.md).

Install OpenMap separately. The six-file archive contains only this companion's four Lua modules, manifest and GPL-3.0 license.
