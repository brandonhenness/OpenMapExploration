# OpenMap Exploration 0.1.0-alpha.2 — Forever

Initial public alpha for **World of Warcraft: Forever**, requiring **OpenMap v0.8.18**.

- Hide individual yellow exploration markers and hover inside their existing outlines for OpenMap's original location and achievement-progress tooltip.
- Add the saved **Hide exploration markers** toggle directly below **Show places to explore** in the existing **Unexplored areas** section. The toggle starts enabled.
- Preserve native outlines and zoomed-out exploration counts; disabling the toggle immediately restores the original markers and marker tooltips.
- Keep native markers for exploration entries without an outline.

Validated with **66 Lua tests and 22 Python tests**, including tests against the installed OpenMap exploration and menu code. The user confirmed the addon and revised setting placement in a limited in-game check. Broader combat, compatibility and performance testing remains pending, so this upload uses the **Alpha** channel.

Supports Forever interface **16001**. Install OpenMap separately; no OpenMap files or assets are included.
