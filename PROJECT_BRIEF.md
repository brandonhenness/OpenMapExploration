# Codex Project Brief — OpenMap Exploration

## 1. Role and objective

Act as a senior World of Warcraft addon developer and open-source project maintainer.

Develop a lightweight, polished companion addon for World of Warcraft: Forever called **OpenMap Exploration** (`OpenMapExploration`).

The purpose of this addon is to improve OpenMap's existing exploration feature by removing the unnecessary yellow exploration markers and transferring their tooltips to the outlined exploration areas themselves.

This should be an extremely focused addon that integrates seamlessly into OpenMap and feels like a native feature rather than a separate application.

## 2. Reference projects

Use my existing addon, Questie Zone Completion, as the baseline for engineering quality, professionalism, documentation, repository organization, testing, packaging, and release automation.

**My existing addon:**
https://github.com/brandonhenness/QuestieZoneCompletion

**OpenMap source repository:**
https://github.com/openmap-world/openmap

**OpenMap developer API:**
https://github.com/openmap-world/openmap/blob/main/docs/api.md

**OpenMap CurseForge project:**
https://www.curseforge.com/wow/addons/openmap

Review these repositories before beginning implementation. In particular, inspect Questie Zone Completion's existing packaging scripts, GitHub Actions workflows, tests, release documentation, and CurseForge publishing implementation.

Match its quality standards without introducing unnecessary complexity into this substantially smaller addon.

## 3. Current problem

OpenMap currently includes a setting called **Show places to explore**, located under its **Unexplored areas** section.

When enabled, OpenMap displays:

- Yellow outlines representing the geographical boundaries of unexplored locations.
- A yellow dot inside each unexplored location.
- A tooltip when hovering over that dot, displaying the location's name and the associated exploration achievement progress.

For example, the tooltip might display:

**Balia'mah Ruins**

Explore Stranglethorn Vale 12/27

The yellow dots introduce unnecessary visual clutter and can easily be mistaken for friendly players or party members because those are also represented by dots on the world map.

The outlined areas already provide sufficient visual information about where the player needs to explore, making the additional dots unnecessary for my preferred map experience.

## 4. Required functionality

### Hide exploration markers

Add a single new setting directly within OpenMap's existing **Unexplored areas** section.

**Setting name:** Hide exploration markers

**Setting description:** Hide the yellow exploration markers and display exploration information when hovering over an outlined unexplored area instead.

Default this setting to enabled.

When enabled:

- Hide OpenMap's individual yellow unexplored-location dots.
- Preserve the existing yellow exploration outlines.
- Preserve the original shape, position, color, opacity, and visibility rules of those outlines.
- Display the exploration tooltip when the mouse cursor is anywhere within the corresponding outlined geographical area.
- Remove the original dot's invisible mouse interaction region if it is no longer needed.
- Preserve OpenMap's zoomed-out exploration summaries and other unrelated functionality.

When disabled:

- Restore OpenMap's original exploration dots.
- Restore the original dot-based tooltip behavior.
- Disable the companion addon's area-based hover behavior.

Changes should take effect immediately without requiring a UI reload whenever technically possible.

The setting must persist between sessions.

### Area-based tooltips

Reuse OpenMap's existing exploration information and tooltip formatting rather than independently calculating achievement progress or maintaining another exploration database.

The entire outlined geographical area should act as the tooltip's hover region.

Where OpenMap uses irregular polygons, use the actual polygon boundaries rather than a rectangular approximation that could trigger tooltips outside the outlined area.

Tooltips must:

- Display the existing unexplored location name.
- Display the existing exploration achievement name and progress.
- Appear when the cursor enters the corresponding area.
- Disappear when the cursor leaves that area.
- Update correctly when the player discovers a location.
- Remain accurate while zooming, panning, resizing, or viewing neighboring zones.
- Follow OpenMap's existing visibility and zoom rules.
- Avoid flickering or displaying stale information.
- Respect the priority of other interactive map elements.

Do not display additional exploration text permanently on the map.

### Integration with OpenMap settings

The setting must appear under OpenMap's existing **Unexplored areas** heading alongside its native exploration setting.

Investigate OpenMap's documented `OpenMapAPI.RegisterMenuToggle` functionality and its support for specifying sections and tabs.

Use the public API wherever possible. Verify whether it can integrate the toggle into the exact existing section and any corresponding native options panel.

Do not invent unsupported API functions or assume that menu registration automatically provides options-panel integration.

The new setting should visually match OpenMap's existing controls.

When **Show places to explore** is disabled, the companion addon must not display exploration tooltips or independently render exploration areas.

Do not create a separate settings window, minimap button, or unnecessary slash commands.

## 5. Non-negotiable engineering requirements

### Independent companion addon

This must be a standalone addon that requires OpenMap.

- Do not fork OpenMap.
- Do not modify OpenMap's installed files.
- Do not redistribute OpenMap's source code, map data, textures, or assets.
- Do not require users to manually patch OpenMap.
- Do not modify unrelated OpenMap settings or saved preferences.
- Do not require Questie, DaylightUI, or any other unrelated addon.

Users must be able to install, update, disable, or uninstall this addon independently of OpenMap.

Disabling or uninstalling the companion must restore normal OpenMap behavior after a reload.

### Investigate before implementing

Inspect the current OpenMap source and the actual Forever release installed locally, if available.

Identify:

- How unexplored-area boundaries are represented.
- How exploration markers are created, refreshed, and removed.
- How exploration tooltips receive their information.
- How OpenMap handles cursor coordinates.
- How exploration state changes are communicated.
- How the existing exploration settings are registered.
- How native map interactions and tooltip priorities are managed.
- Which functions and data structures are publicly accessible.

Prefer supported APIs and callbacks. Investigate `OpenMapAPI.CursorPosition`, map visibility functions, and view-change callbacks where relevant.

If public APIs do not expose enough functionality, implement the smallest practical compatibility layer using verified, narrowly scoped integration points.

Document every dependency on OpenMap internals. If the necessary functionality cannot be implemented safely without changes to OpenMap itself, document the limitation and identify the minimal upstream API addition needed rather than implementing a fragile workaround.

### Compatibility and graceful failure

Target WoW Forever, currently using:

`## Interface: 16001`

Verify the current interface version before publication.

Use the Forever-compatible OpenMap release rather than assuming Retail and other Classic client implementations are interchangeable.

Validate integration points before using them. If a future OpenMap update changes an internal contract, leave its original exploration behavior intact rather than partially applying the modifications.

Handle missing, disabled, or incompatible dependencies gracefully. Avoid repetitive error messages.

### Preserve normal map behavior

The addon must not interfere with:

- Friendly player, party, or raid markers.
- Player position indicators.
- Quest markers.
- Gathering nodes.
- Flight masters and transportation icons.
- Dungeon and raid markers.
- Custom map pins.
- Waypoints.
- Existing map tooltips.
- Map dragging, clicking, zooming, or resizing.
- OpenMap's drawing functionality.
- Combat-compatible map behavior.

Only target the individual markers belonging to OpenMap's exploration feature.

Do not identify markers solely by their texture, color, or appearance.

Area-based tooltips should not require large mouse-capturing frames that prevent normal interaction with the world map.

## 6. Performance requirements

Performance is particularly important because OpenMap can display numerous neighboring zones simultaneously.

The addon must remain lightweight even when many unexplored areas are visible.

- Reuse existing OpenMap data and coordinate transformations.
- Avoid scanning all exploration areas across the entire world.
- Limit hover calculations to relevant visible areas.
- Use inexpensive bounding checks before more detailed polygon checks where appropriate.
- Prefer event-driven updates and existing OpenMap callbacks.
- If continuous cursor tracking is necessary, enable it only while the relevant map and exploration layer are visible.
- Avoid rebuilding exploration boundaries or tooltip contents every frame.
- Avoid unnecessary frame creation, repeated table allocations, and garbage collection pressure.
- Account for reused or pooled exploration markers.
- Release temporary state when no longer needed.

There should be no noticeable reduction in map responsiveness when zooming or panning.

## 7. Project architecture

Keep the runtime implementation as small as reasonably possible. Do not introduce unnecessary abstractions, frameworks, libraries, or modules.

Suggested repository structure:

- `OpenMapExploration.toc`
- `Core.lua`
- `OpenMapAdapter.lua`
- `README.md`
- `CHANGELOG.md`
- `PROJECT_BRIEF.md`
- `LICENSE`
- `.gitignore`
- `.gitattributes`
- `.pkgmeta`
- `.github/workflows/`
- `docs/`
- `tests/`
- `tools/`
- `branding/`

Adjust this structure based on the actual implementation requirements.

Use a dedicated SavedVariables table belonging to OpenMap Exploration.

Keep OpenMap-specific integration logic isolated so that compatibility fixes can be made without rewriting the rest of the addon.

Use descriptive identifiers, consistent formatting, and comments explaining non-obvious integration decisions.

Use GPL-3.0 as the proposed project license, consistent with my existing addon, after verifying compatibility with any reused code.

## 8. Testing and quality assurance

Implement automated tests wherever practical, following the conventions established in Questie Zone Completion.

Test at minimum:

- Correct default setting initialization.
- Saved setting persistence.
- Enabling and disabling marker suppression.
- Restoration of native behavior.
- Point-in-polygon calculations, if required.
- Hovering inside and outside irregular exploration boundaries.
- Overlapping or adjacent exploration areas.
- Correct tooltip cleanup.
- Newly discovered locations.
- Repeated map opening and closing.
- Reused exploration markers.
- Missing or incompatible OpenMap integration points.
- Safe initialization and repeated settings registration.
- Manifest validity and ZIP contents.
- Release version and publishing configuration validation.

Create a manual in-game testing matrix covering:

- Multiple zones with unexplored locations.
- Adjacent zones visible simultaneously.
- Different zoom levels.
- Friendly players and party members near unexplored areas.
- Questie and gathering addon compatibility.
- Windowed and maximized maps.
- Map dragging, resizing, drawing, and waypoint placement.
- Exploration during combat.
- Discovering a new area.
- Disabling the native exploration setting.
- Disabling the companion setting.
- Reloading, relogging, and switching characters.
- Map performance during repeated zooming and panning.

Never fabricate in-game test results. Clearly distinguish automated validation from actual client testing.

## 9. Documentation and branding

Produce professional, concise documentation consistent with Questie Zone Completion.

### README.md

Include:

- Addon name and short description.
- Explanation of the visual clutter problem.
- Before-and-after screenshots when genuine screenshots become available.
- Feature summary.
- Installation instructions.
- OpenMap dependency.
- Instructions for locating the new setting.
- Supported WoW Forever client and tested OpenMap versions.
- Known limitations.
- GitHub and CurseForge links.
- Bug reporting instructions.
- License and appropriate OpenMap attribution.

### Additional documentation

Provide:

- `PROJECT_BRIEF.md` — this project's goals and scope.
- `docs/openmap-integration.md` — verified integration points, inspected upstream versions, compatibility assumptions, and limitations.
- `docs/testing.md` — automated checks and manual testing matrix.
- `docs/releasing.md` — release automation setup, publication instructions, and troubleshooting.
- `CHANGELOG.md` — versioned, user-friendly release notes.

Prepare the branding directory for future CurseForge artwork and promotional screenshots. Keep branding consistent with the addon's focused purpose and Warcraft's visual style.

Do not imply that this is an official OpenMap product or redistribute OpenMap artwork without appropriate permission.

## 10. GitHub and CurseForge release automation

Use Questie Zone Completion's existing release infrastructure as the reference implementation.

The goal is for future releases to be automatically validated, packaged, published to GitHub Releases, and uploaded to CurseForge when I push a version tag.

### Continuous integration

Normal branch pushes and pull requests must run validation without publishing anything.

Include:

- Lua syntax validation.
- Automated Lua behavioral tests.
- Python tests for packaging and publishing tooling where applicable.
- TOC and dependency validation.
- Distributable ZIP validation.

### Automated releases

Support semantic version tags such as:

- `v0.1.0-alpha.1`
- `v0.1.0-beta.1`
- `v0.1.0`
- `v0.1.1`

The release workflow must:

1. Validate the release tag and source.
2. Run all required automated tests.
3. Stamp the addon version into its manifest.
4. Generate the installable Forever ZIP.
5. Validate the ZIP contents and directory structure.
6. Generate a SHA-256 checksum.
7. Create the appropriate GitHub Release or prerelease.
8. Upload the exact same validated ZIP to CurseForge when publishing is enabled.
9. Use the appropriate CurseForge alpha, beta, or release channel.
10. Record the CurseForge upload result and confirmed file ID.

The archive should contain only the runtime addon files and license, under the `OpenMapExploration/` directory.

Exclude development scripts, tests, documentation, GitHub workflows, and promotional assets unless explicitly required at runtime.

### CurseForge integration

Review and adapt Questie Zone Completion's existing packaging and publishing implementation, including its use of BigWigsMods/packager and strict CurseForge publishing validation.

The reference project's release documentation identifies Forever 1.60.1 using game-version ID `17053` and game-version type `88568`. Treat these as previously verified reference values and independently confirm the current mapping before publishing.

Declare OpenMap as a required CurseForge dependency using its verified project relationship identifier.

Do not reuse Questie Zone Completion's project ID, dependency metadata, release receipts, or project-specific identifiers.

Use repository secrets and variables consistent with my existing addon:

- `CF_API_TOKEN`
- `CF_PROJECT_ID`
- `CF_GAME_VERSION_ID`
- `CF_PUBLISH_ENABLED`
- `RELEASE_ENABLED`

Never hardcode credentials.

Publishing must remain disabled until the new CurseForge project has been created and the required configuration is present.

Preserve the reference project's safeguards for preventing duplicate uploads, verifying artifact integrity, recording upload receipts, handling interrupted uploads, and safely rerunning failed workflows.

Use least-privilege workflow permissions and prevent concurrent publication of the same tag.

### First-release setup

Document exactly what I need to do to:

1. Create the GitHub repository.
2. Create the CurseForge addon project.
3. Obtain and configure the new project's ID.
4. Configure the CurseForge upload token.
5. Verify the Forever game-version mapping.
6. Configure required dependencies and repository variables.
7. Enable release publishing.
8. Create and push the first version tag.
9. Verify successful distribution on both platforms.

Prepare the automation without publishing an initial release until authorized.

## 11. Acceptance criteria

The addon is considered successful when:

- OpenMap contains a native-looking **Hide exploration markers** setting under **Unexplored areas**.
- Enabling the setting removes the yellow exploration dots without removing the outlines.
- Hovering anywhere inside an unexplored area displays its original exploration tooltip.
- Hovering outside the area does not display its tooltip.
- Friendly player markers remain completely unaffected.
- Discovering an area updates the display correctly.
- Normal map interactions remain functional.
- Disabling the setting restores native OpenMap behavior.
- The preference persists across reloads and sessions.
- OpenMap's source files remain unmodified.
- The addon introduces no noticeable performance degradation.
- Automated validation and packaging pass.
- Professional documentation and GitHub-to-CurseForge release automation are complete.

## 12. Scope boundaries

This addon is intended to solve one small problem exceptionally well.

Do not introduce:

- Custom exploration databases.
- Exploration route planning.
- Additional map overlays.
- Achievement trackers.
- Custom map themes.
- Independent exploration rendering systems.
- Separate settings panels.
- Unnecessary dependencies.
- Unrelated OpenMap enhancements.

Keep the feature set minimal while maintaining professional engineering and distribution standards.

## 13. Execution instructions

Begin by inspecting OpenMap and Questie Zone Completion, then implement the smallest reliable solution that meets the requirements.

Work autonomously and make reasonable technical decisions without repeatedly requesting approval for minor implementation details.

Prioritize compatibility, maintainability, performance, and a seamless native user experience over feature expansion.

Do not stop after producing a plan or scaffolding the repository. Implement the working addon, automated tests, packaging, documentation, and release infrastructure.

At completion, provide:

- A summary of the implemented functionality.
- The verified OpenMap integration approach.
- A list of completed tests and their actual results.
- Any outstanding in-game verification requirements.
- The location of the installable development ZIP.
- Installation and testing instructions.
- Any remaining GitHub or CurseForge configuration steps.

The final product should feel like a small, professionally maintained extension of OpenMap itself.