# Changelog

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
