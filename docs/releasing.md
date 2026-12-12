# Releases

Publishing is disabled by default. After a limited in-game check of the addon and
revised settings placement, the user authorized the initial CurseForge publication
on **2026-12-11**. **0.1.0-alpha.2** was submitted once on the **Alpha** channel as file **10233238**
and is **Under Review**;
the broader manual test matrix remains pending. Leave `RELEASE_ENABLED` and
`CF_PUBLISH_ENABLED` unset until the corresponding service configuration is ready.
Automatic publication after approval was selected. The upload is confirmed, but
moderator approval and the public project/file listing have not been confirmed.

## Current project setup

The new **OpenMap Exploration** CurseForge project was created on **2026-12-11**
using the signed-in author portal:

- Project ID: **1868632**; slug: **`openmap-exploration`**.
- [Public project URL](https://www.curseforge.com/wow/addons/openmap-exploration)
  and [owner preview](https://www.curseforge.com/wow/addons/openmap-exploration/preview).
- [Author file management](https://authors.curseforge.com/#/projects/1868632/files).
- Original logo: `branding/curseforge-icon.png`, uploaded and its full crop inspected.
- Default required dependency: **OpenMap**, project **1735937**, configured and saved in the portal.
- Upload target checked in the live form: **WoW Forever > 1.60.1**. API numeric version IDs remain unverified.
- Final project-stamped ZIP: **21,031 bytes**, SHA-256 `1a7aa74348ef7944a369e00ec6dbe0de9850a0cd11b5d1f20def9d01681dccc5`.
- First file upload: **confirmed**, file **10233238**, status **Under Review**.
- [Author file receipt](https://authors.curseforge.com/#/projects/1868632/files/10233238).
- Portal timestamp: **Dec 11, 2026, 5:22 PM America/Los_Angeles** (approximately `2026-12-12T01:22Z`, minute precision).
- The final file list contained exactly **one file**. The file edit view confirmed its changelog, **1.60.1** game version, and required **OpenMap** dependency.
- Automatic publication after moderator approval was selected. The portal-provided CDN URL was downloaded successfully (HTTP 200): **21,031 bytes**, byte-identical to the submitted ZIP with SHA-256 `1a7aa74348ef7944a369e00ec6dbe0de9850a0cd11b5d1f20def9d01681dccc5`. The public project/file listing remains unconfirmed.

No GitHub repository or remote is connected, and no GitHub Actions publication
variables or secrets have been configured. `CF_PROJECT_ID` should be **1868632**
when that automation is configured. The live portal selection for Forever
**1.60.1** has been checked. Its API numeric mapping is still unverified and must
be confirmed before API-based automated uploads. The confirmed upload and CDN verification do not establish moderator approval or a public project/file listing. The initial release ledger is [0.1.0-alpha.2.json](releases/0.1.0-alpha.2.json).

## Inspected reference

The implementation follows the local
[Questie Zone Completion](https://github.com/brandonhenness/QuestieZoneCompletion)
checkout at `359057eb31f90583db3e1a470445f5e25556f128`: its packaging and publishing
tools, Python tests, three Actions workflows, `.pkgmeta`, and release documentation
were reviewed. Adapted Python code remains under this project's GPL-3.0 license.
No project ID, token, release receipt, Questie dependency, or optional companion is
copied into this project's distribution.

The release build uses
[BigWigsMods/packager](https://github.com/BigWigsMods/packager/tree/01e8631a69c69d7654c788d152630d5fed9e3812)
at the reference's reviewed commit, with uploads disabled (`-d -u -g forever`).
That exact local packager checkout and its `release.sh` and `action.yml` were
also inspected: `-d` skips uploads, `-u` selects Unix line endings, and `16???`
interfaces map to Forever.
The ordinary `.toc` filename works with its Forever support. The strict publisher
performs the upload separately: it requires an exact live game-version mapping,
never retries an ambiguous upload POST, and records a durable intent and receipt.

## Pipeline

Branch pushes and pull requests run Lua 5.1 syntax checks and behavioral tests,
Python package/publisher tests, manifest checks and runtime ZIP validation. They
cannot publish. The **Release distribution** workflow handles both version tag
pushes and newly published GitHub Releases (`release: published`). CI and release
validation also fetch the audited OpenMap exploration
and menu modules at commit `c57b2f83c0ed986cc2c2aefb5cff3a64d1e4faee`, require their recorded
SHA-256 hashes, and execute the optional native-source smoke suites. The fetched source is
excluded from all packages. Tags must be `vMAJOR.MINOR.PATCH`, optionally `-alpha.N` or
`-beta.N`, with positive `N` and no leading zeroes. The tag and workflow commit
must identify the checked-out, unmodified tracked source.

Tag-push workflows test first, package with BigWigs, compare the archive members
to source, stamp the manifest version, normalize the final ZIP and generate its
SHA-256 sidecar. Only these five members are allowed:

```text
OpenMapExploration/
  OpenMapExploration.toc
  OpenMapAdapter.lua
  OpenMapMenu.lua
  Core.lua
  LICENSE
```

OpenMap and its assets are never included. On a tag push, the publisher validates
the downloaded workflow artifact against the tagged source and checksum again.
It creates a draft GitHub Release, preserves immutable ZIP and checksum assets,
optionally uploads those **same ZIP bytes** to CurseForge, stores the confirmed
file ID, then publishes the GitHub Release. Alpha/beta tags select the matching
CurseForge channel and GitHub prerelease flag; stable tags such as `v0.1.0` select
CurseForge `release` and a regular GitHub Release.

When a maintainer publishes a GitHub Release through the UI or an external tool,
the workflow downloads its existing `OpenMapExploration-vVERSION-forever.zip`
and matching `.zip.sha256` sidecar. It runs source, Lua and Python validation,
checks the checksum and every ZIP member against the exact tagged source, then
uploads that existing ZIP to CurseForge. It **never rebuilds** the published ZIP
or changes the GitHub Release's publication status. The release's own description
becomes the CurseForge changelog. Its prerelease flag must agree with the tag;
missing assets, changed bytes, wrong channel or an invalid tag stop distribution.

Both entry points use the same tag concurrency group and durable upload assets,
so a matching confirmed receipt prevents a second upload. Tag automation publishes
directly rather than relying on a second event: GitHub does not start another
workflow for release events generated using `GITHUB_TOKEN`. See GitHub's
[workflow trigger rules](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow)
and [release event documentation](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#release).

Only the publication job has `contents: write`. Other jobs have read permission.
Per-tag concurrency is serialized with cancellation disabled. No credentials are
stored in source, included in the ZIP or passed as command arguments.

## First-release setup

1. Create a GitHub repository for **OpenMap Exploration**, preferably named
   `OpenMapExploration`. Push this reviewed source to it; verify the existing
   `origin` URL before adding or replacing a remote. Ordinary pushes run CI.
   Configure branch and tag protections for maintainers as appropriate. Actions
   must be allowed to create GitHub Releases using `GITHUB_TOKEN`.
2. The CurseForge project is already created: **1868632**, slug
   **`openmap-exploration`**. Use its [author page](https://authors.curseforge.com/#/projects/1868632/files)
   rather than creating a duplicate. It has its own project name and original
   logo. Keep its supported Forever flavor and GPL-3.0 license. Set
   `X-Curse-Project-ID` in the TOC to **1868632** for client recognition.
3. Set Actions repository variable `CF_PROJECT_ID` to **1868632** once the
   GitHub repository exists.
   This is different from both a game-version ID and an uploaded-file ID.
4. Generate a scoped upload token on the
   [CurseForge API token page](https://authors.curseforge.com/account/api-tokens)
   and add it as Actions repository secret `CF_API_TOKEN`. Never commit the token.
5. Verify the current client with `select(4, GetBuildInfo())`; this source targets
   interface `16001` / Forever `1.60.1`. Run the **CurseForge preflight** workflow.
   It reads the authenticated live version list without uploading anything and
   prints the unique matching version. The reference previously verified
   game-version ID `17053` and type `88568`; **this project's implementation session
   did not independently authenticate that mapping**. Set `CF_GAME_VERSION_ID`
   only after preflight confirms it. Run preflight again after setting the variable
   to verify the approved ID. Every upload rechecks exact type, name and ID.
6. Declare OpenMap as a Required Dependency in the CurseForge project. The upload
   API uses the verified relationship slug `openmap`, corresponding to
   [OpenMap project 1735937](https://www.curseforge.com/wow/addons/openmap).
   `.pkgmeta` and the strict upload metadata already use that slug. OpenMap's ID
   must never be used as this companion's upload target.
7. Complete and record the available [in-game checks](testing.md), review release
   notes, and authorize a release. Set repository variable `RELEASE_ENABLED=true`
   to allow GitHub publication. Set `CF_PUBLISH_ENABLED=true` only after all
   CurseForge configuration is present. Missing CurseForge credentials or an
   incorrect mapping fail before creating the GitHub draft. Leaving only the
   CurseForge gate unset allows GitHub-only releases; leaving the release gate
   unset builds tagged artifacts for review without publishing.
8. For the authorized stable **0.1.0** release, update `CHANGELOG.md`, disclose the
   actual extent of client verification, run the checks below, commit the reviewed
   changes and deliberately tag that commit:

   ```powershell
   python tools/package.py
   lua5.1 tests/run.lua
   python -m unittest discover -s tests -p 'test_*.py' -v
   python tools/package.py --version v0.1.0 --output dist/OpenMapExploration-v0.1.0-forever.zip
   git tag -a v0.1.0 -m 'OpenMap Exploration 0.1.0'
   git push origin v0.1.0
   ```

   Lua executable names vary locally. CI compiles the runtime and every Lua test
   with `luac5.1 -p`. Tooling requires Python 3.10 or newer; CI uses Python 3.14.
   A stable channel does not imply that outstanding manual checks were completed;
   keep their status accurate in the testing notes and release description.
9. Inspect Actions, the GitHub ZIP and checksum, and the CurseForge receipt's
   numeric file ID. Confirm Forever version, channel and Required Dependency
   in the author portal. API acceptance does not establish moderation approval
   or public availability. Download both platform ZIPs, compare SHA-256 to the
   published sidecar, and smoke-test the published archive in the client.

For a local read-only version check with the token already in the process
environment, run `python tools/publish.py --list-versions`. Never paste the token
into a command, tracked file, issue or workflow log.

## Publishing a release through GitHub

After the repository gates and CurseForge secret/version mapping are configured,
each newly published GitHub Release distributes automatically. Create its draft
against the intended version tag, attach the validated versioned Forever ZIP and
its generated SHA-256 sidecar, write the release notes, and set the prerelease
flag consistently with the tag before publishing. For `v0.1.0`, leave prerelease
unchecked. If creating a new tag also starts tag automation, both workflows
serialize on the tag and the shared receipt prevents duplicate uploads.

The release-published path requires both `RELEASE_ENABLED=true` and
`CF_PUBLISH_ENABLED=true` to upload. Its validation still runs with publishing
disabled. If a release was published before its assets were attached, add the
correct immutable ZIP and checksum and rerun the failed workflow. Do not replace
an already distributed archive or move its tag. A rerun downloads the same named
assets, revalidates them, and honors any prior upload intent or receipt.

## Reruns and interrupted uploads

Existing ZIP/checksum assets are immutable. Reruns reuse identical assets and
reject different bytes. Never move a release tag. Windows/Linux ZIP compression
can differ despite identical normalized members; the validated workflow artifact
and its published checksum define the distribution identity.

Immediately before its single CurseForge POST, the publisher stores
`curseforge-upload-intent.json` as a GitHub Release asset. After a positive API
file ID it stores `curseforge-upload-receipt.json`, which contains that file ID and
an identity with tag, ZIP hash, project, version mapping and channel. A matching
receipt prevents another POST on rerun, including after GitHub finalization fails.

An intent without a receipt stops automatic recovery. CurseForge may have accepted
the upload even if the response or receipt write failed. Inspect the project and
Actions logs before changing anything:

- If no upload was accepted, delete **only** the orphaned intent asset and rerun.
  Resolve uncertainty with CurseForge support before attempting another upload.
- If the exact file was accepted, verify its artifact/hash, mapping and channel,
  then manually attach a receipt containing the unchanged intent as `identity`
  and the confirmed positive numeric `fileID`:

  ```json
  {"identity": {"...": "exact contents of the intent object"}, "fileID": 123456}
  ```

  The object and ID above are illustrative. Use the real verified values, then
  rerun; the publisher validates the identity before finishing.

Never delete an intent merely to bypass an uncertain outcome. Network response
bodies are omitted from errors to avoid exposing credentials. Authenticated
requests refuse redirects; GitHub asset downloads may follow a signed HTTPS
GitHub content URL without forwarding the authorization header.

The upload follows the official
[CurseForge Upload API](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api):
`/api/game/wow/versions` and `/api/projects/{projectId}/upload-file`, using
multipart `metadata` and `file` fields and the `X-Api-Token` header.
