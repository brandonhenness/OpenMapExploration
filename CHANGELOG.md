# Changelog

## 0.2.3 — 2026-12-17

- Restore compatibility with **OpenMap v0.8.19.1**. The 0.2.2 minimum-version parser only accepted three-part release numbers and rejected this four-part hotfix despite unchanged integration code.
- Remove OpenMap release-label checks entirely. Require the Forever client, compatible public API and the actual integration features and structures instead, so release-number formatting alone cannot disable the companion.
- Isolate optional native options, menu registration/refresh and options-notification failures from map rendering. Preserve saved preferences and existing geometry, mouse and rollback checks.
- Add the actual pinned v0.8.19.1 exploration/menu source to CI and release validation alongside v0.8.18 and v0.8.19.

Published [v0.2.3 on GitHub](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.3) and uploaded the identical ZIP to CurseForge as **Release file 10375709** for Forever **1.60.1**. The [receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.3/curseforge-upload-receipt.json) confirms acceptance; both downloaded archives and all six source members were verified. Hosted checks passed **129 Lua cases per tested OpenMap version and 31 Python cases**. Public listing and moderation remain unverified.

## 0.2.2 — 2026-12-15

- Restore compatibility with **OpenMap v0.8.19**. The previous exact-version checks disabled the companion after OpenMap updated, although its exploration and menu integration contracts remain compatible.
- Replace the exact-version allowlist with a shared minimum of **OpenMap v0.8.18+** for stable releases, requiring API major 1 and API version 7 or newer. Keep the existing feature and structure checks so compatible updates continue working and incompatible integrations retain native behavior.
- Test against pinned v0.8.18 and v0.8.19 sources using their actual versions, and cover newer version numbers without changing saved settings.

Published [v0.2.2 on GitHub](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.2) and uploaded the same ZIP to CurseForge as **Release file 10322985** for Forever **1.60.1**. The [receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.2/curseforge-upload-receipt.json) confirms acceptance; GitHub and CurseForge CDN archives match byte-for-byte. Public listing and moderation remain unverified. Local and hosted checks passed **125 Lua cases per tested OpenMap version and 31 Python cases**; client confirmation remains pending.

## 0.2.1 — 2026-12-12

- Add a saved **Area shading opacity** slider directly below **Shade unexplored areas**, using the same native style as OpenMap's other sliders. Adjust the fill immediately from 0–100% in 1% steps, independently of border opacity; the account-wide default is 16%.
- Keep the gold hover fill slightly stronger at 1.25 times the chosen opacity, capped at 100%. A 0% setting remains transparent during hover.

Published [v0.2.1 on GitHub](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.1) and uploaded the same ZIP to CurseForge as **Release file 10266387** for Forever **1.60.1**. The [upload receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.1/curseforge-upload-receipt.json) confirms acceptance; GitHub and HTTP-200 CurseForge CDN downloads match byte-for-byte. The new file's public listing and moderation status remain unverified. Local and hosted validation passed **120 Lua tests and 31 Python tests**; detailed client checks remain pending.

## 0.2.0 — 2026-12-12

- Add **Shade unexplored areas**, a saved checkbox directly below **Show places to explore** in the OpenMap menu and native options. It starts off, fills the exact unexplored polygons with subtle dark gray, and highlights gold during existing area hover. Holes and gaps stay clear; native exploration visibility and discovery remain authoritative.
- Make exploration outlines gray at 40% opacity by default while **Hide exploration markers** is enabled, reducing map clutter. Preserve explicit saved opacity values from earlier development builds.
- Add a saved **Area border opacity** slider below **Hide exploration markers** in the OpenMap menu and native options. Adjust idle borders immediately from 0–100% in 1% steps; the preference is account-wide and survives reloads.
- Match the menu slider to OpenMap's existing controls using the client's native slider with stepper arrows when available, including matching icon, fonts, spacing and gold percentage; retain a standard WoW fallback.
- Highlight the hovered area's existing boundary in OpenMap's gold at 90% opacity alongside its native tooltip; return it to gray when hover ends.
- Preserve native outline shape, position and thickness, and restore original styling when the setting is disabled, before lines return to their native pool, or if a compatibility check fails.

Released with the menu ordered **Show places to explore → Shade unexplored areas → Hide exploration markers → Area border opacity**. Earlier client checks cover the addon and opacity adjustment; detailed new fill, final menu arrangement, combat and performance checks remain pending. The prior **0.1.0** archives are unchanged.

Published [v0.2.0 on GitHub](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.0) and on [CurseForge as Release file 10265319](https://www.curseforge.com/wow/addons/openmap-exploration/files/10265319) for Forever **1.60.1**. The [upload receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.0/curseforge-upload-receipt.json) confirms acceptance, and GitHub/CurseForge CDN downloads match byte-for-byte. Subsequent browser verification confirmed 0.2.0 as the public main file and the updated project description with shading, opacity controls and the revised setting order.

## 0.1.0 — 2026-12-11

- Promote the client-confirmed exploration behavior and native setting placement to the stable **Release** channel for CurseForge client distribution.
- Publish the source and issue tracker at [brandonhenness/OpenMapExploration](https://github.com/brandonhenness/OpenMapExploration).
- Validate version tags and newly published GitHub Releases, distribute the exact same Forever ZIP to CurseForge, and preserve checksums and upload receipts to prevent duplicate uploads.
- Expand packaging and publishing coverage to **30 Python tests**, alongside **66 Lua tests**.

The runtime behavior is unchanged from the approved alpha.2 build. Stable publication was explicitly requested; the broader manual combat, performance and compatibility matrix remains pending.

Published [v0.1.0 on GitHub](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.1.0) and uploaded the exact same ZIP automatically to CurseForge as stable **Release file 10234952** for Forever **1.60.1**. CurseForge currently reports **Under Review**; the new project awaits moderator approval. The GitHub and CurseForge CDN archives were downloaded and verified byte-identical.

## 0.1.0-alpha.2 — submitted for review, 2026-12-11

- Place **Hide exploration markers** directly below **Show places to explore** in OpenMap's existing **Unexplored areas** section.
- Remove the companion's empty duplicate heading while retaining native checkbox styling, favorite behavior, wrapped rows and scrolling.
- Preserve OpenMap's ordinary menu layout if the audited private menu contract is unavailable.

The user confirmed the addon and revised menu placement in the client and authorized publication of this initial alpha. This limited smoke check does not complete the wider [manual test matrix](docs/testing.md). CurseForge accepted the single upload as **file 10233238**, Alpha for Forever **1.60.1**. The file is **Under Review**; automatic publication after approval is selected, and the public listing is not yet confirmed.

## 0.1.0-alpha.1 — unreleased

Initial development build for **World of Warcraft: Forever**, interface `16001`, requiring **OpenMap v0.8.18**.

- Hide individual yellow exploration markers while preserving OpenMap's existing outlines and zoomed-out summaries.
- Reuse the original exploration tooltip when hovering within native polygon boundaries.
- Add a saved **Hide exploration markers** setting with immediate restoration of native behavior when disabled.
- Prepare automated validation, runtime-only ZIP packaging and gated GitHub/CurseForge publication.

This initial build used a separate **Unexplored areas** heading in Look because OpenMap's public menu extension API does not merge native sections. Native options integration is separate. Unsupported OpenMap versions retain their native behavior. See [testing](docs/testing.md) and [release setup](docs/releasing.md).
