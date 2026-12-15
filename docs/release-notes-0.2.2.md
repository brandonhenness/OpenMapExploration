# OpenMap Exploration 0.2.2

Restore compatibility with **OpenMap v0.8.19** for **World of Warcraft: Forever 1.60.1**.

- Replace the exact-version lock with a minimum of **stable OpenMap v0.8.18+**. Compatible updates no longer disable the companion solely because the OpenMap version number changes.
- Accept additive public API updates while requiring **API major 1, API version 7 or newer**, and the existing integration features and structures. Incompatible integrations retain native OpenMap behavior.
- Preserve saved marker hiding, shading and both opacity settings, along with existing area hover and menu placement.
- Test pinned OpenMap v0.8.18 and v0.8.19 sources under their actual versions. Fixtures also cover later release numbers, older or malformed versions, changed API majors and missing integration features.

Validation passed **125 Lua cases against each tested OpenMap version**, **31 Python cases**, compilation of all **11 Lua files**, and syntax checks for **7 Bash workflow blocks**. These are source and automated checks; fresh client confirmation after `/reload`, detailed rendering, combat and performance checks remain pending in [the testing guide](https://github.com/brandonhenness/OpenMapExploration/blob/main/docs/testing.md).

Install OpenMap separately. The six-file archive contains only this companion's four Lua modules, manifest and GPL-3.0 license. Existing published archives remain unchanged.
