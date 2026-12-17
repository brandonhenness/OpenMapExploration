# OpenMap Exploration 0.2.3

Restore compatibility with **OpenMap v0.8.19.1** for **World of Warcraft: Forever 1.60.1**, and make compatible updates less sensitive to release-number formatting.

- Remove release-label checks. The previous parser rejected the four-part hotfix number even though OpenMap's integration code was unchanged.
- Check **API major 1, API version 7 or newer**, and the actual exploration functions and structures. Release-label formatting no longer decides whether the companion loads.
- Isolate optional native options, menu registration and refresh, and options notifications from map rendering. Saved marker hiding, shading and both opacity settings are retained.
- Test pinned OpenMap **v0.8.18, v0.8.19 and v0.8.19.1** sources under their actual versions, including missing or failing settings APIs and differently formatted release labels.

Validation passed **129 Lua cases against each of the three tested OpenMap versions**, **31 Python cases**, compilation of all **11 Lua files**, and syntax checks for **7 Bash workflow blocks**. These automated checks do not complete fresh client confirmation after `/reload`, detailed rendering, combat or performance checks; see [the testing guide](https://github.com/brandonhenness/OpenMapExploration/blob/main/docs/testing.md). Future private API changes can still require a compatibility fix.

Install OpenMap separately. The six-file archive contains only this companion's four Lua modules, manifest and GPL-3.0 license. Existing published archives are unchanged.
