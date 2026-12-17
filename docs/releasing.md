# Releases

Stable **[0.2.3](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.3)**
is published from source `ab7687a077af87e329f29730f2f13f6fd3a55b75`. It restores
OpenMap v0.8.19.1 compatibility by checking the API and required features instead
of the release label, and isolates optional settings failures from map rendering.
The [release workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/50007471438)
completed validation and publication, confirming CurseForge **Release file
10375709** for Forever **1.60.1**. Its [durable receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.3/curseforge-upload-receipt.json)
confirms upload acceptance; public listing and moderation remain unverified.

Authenticated [preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/50007034069),
[branch CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/50007218127)
and release validation passed. Checks passed **129 Lua cases against each of
OpenMap v0.8.18, v0.8.19 and v0.8.19.1**, **31 Python cases**, compilation of
all **11 Lua files**, and syntax checks for **7 Bash workflow blocks**. Client
confirmation remains pending.

The official six-file ZIP is **27,772 bytes**, SHA-256
`d365795dee9114e99fcd9c38fbe6908f18c16302908e4b21d4a45f0f21be7974`.
GitHub and HTTP-200 CurseForge CDN downloads match byte-for-byte; every member
matches tagged source. All six official files were installed and byte-verified
after checking the prior-file backup. See the [0.2.3 ledger](releases/0.2.3.json).
The updated project description is prepared locally; its live update remains pending.

## Previous 0.2.2 distribution record

Stable **[0.2.2](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.2)**
is published from source `f4de39a3a1d651bffbbe188dbb3de525f4ce3659`. It restores
OpenMap v0.8.19 compatibility and accepts stable v0.8.18+ with the compatible
API and required features. The [release workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49512115436)
completed validation and publication, confirming CurseForge **Release file
10322985** for Forever **1.60.1**. Its [durable receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.2/curseforge-upload-receipt.json)
confirms upload acceptance; public listing and moderation remain unverified.

Authenticated [preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49511640490),
[branch CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49511855750)
and release validation passed. Local and hosted checks passed **125 Lua cases
against each tested OpenMap version and 31 Python cases**; all **11 Lua files**
compiled and **7 Bash workflow blocks** passed syntax checks. Client checks remain pending.

The official six-file ZIP is **27,761 bytes**, SHA-256
`502539eebf37a5085a05d82c9053ef562b4f595ee6492cb971146e878ce4644a`.
GitHub and HTTP-200 CurseForge CDN downloads match byte-for-byte; all members
match tagged source. All six official files were installed locally after a
verified backup. See the [0.2.2 ledger](releases/0.2.2.json). The prepared project
description includes the compatibility policy; its live update remains pending.

## Previous 0.2.1 distribution record

Stable **[0.2.1](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.1)**
is published from source `550db94f63760e9344e56f67f86a62bf33da07aa`. It adds
the separate native-style **Area shading opacity** slider, defaulting to 16%.
The [release workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49060844149)
completed validation and publication, confirming CurseForge **file 10266387** on
the **Release** channel for Forever **1.60.1**. Its
[durable upload receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.1/curseforge-upload-receipt.json)
confirms acceptance. Public listing and moderation status for this new file remain
unverified; the earlier 0.2.0 public availability record below is unchanged.

Authenticated [preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49060705866),
[branch CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49060770161)
and release validation all passed. Local and hosted checks passed **120 Lua tests
and 31 Python tests**; all **10 Lua files** compiled. The detailed client matrix
remains pending. The new slider project description is prepared locally in
[curseforge-description.md](curseforge-description.md); its live update is pending.

The official six-file ZIP is **27,606 bytes**, SHA-256
`d5fa778992bde0ab7a75d44cf0bafa71ef8e9a076f27a94ae171a3bb8c8c8ea7`.
GitHub and HTTP-200 CurseForge CDN downloads match byte-for-byte; all six members
match tagged source. The official files were installed locally after backing up
and verifying the prior installation. See the [0.2.1 release ledger](releases/0.2.1.json).

## Previous 0.2.0 distribution record

Stable **[0.2.0](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.2.0)**
is published from source `08a1e9c074f4f7acee245db170a73604c187e3cc`. It adds
configurable subdued borders, native-style opacity controls, optional polygon
shading and the revised exploration settings order. The
[release workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49053909686)
completed validation and publication, confirming CurseForge **file 10265319** on
the **Release** channel for Forever **1.60.1**. The
[durable upload receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.2.0/curseforge-upload-receipt.json)
records its immutable identity. Subsequent browser verification confirmed
[0.2.0 as the public main file](https://www.curseforge.com/wow/addons/openmap-exploration/files/10265319).
The author portal accepted the updated project description, which was verified
after reloading and on the public page. The detailed client test matrix remains pending.

Local and hosted release validation passed 111 Lua cases and 31 Python cases. Authenticated
[preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/49053606143)
verified the live approved Forever version mapping. CI and release setup now
install Lua from Ubuntu's own package sources, avoiding unrelated third-party
repository failures while retaining package signature checks.

The official six-file ZIP is **27,071 bytes**, SHA-256
`0f4d96a2241e6398e038a2bfc121b495847a8be6f7eab46b5c85c44d961b2887`.
GitHub and HTTP-200 CurseForge CDN downloads match byte-for-byte; all six members
match tagged source. The same official files were installed locally after a
verified backup. See the [0.2.0 release ledger](releases/0.2.0.json).

## Previous 0.1.0 distribution record

Stable **0.1.0** was [published on GitHub](https://github.com/brandonhenness/OpenMapExploration/releases/tag/v0.1.0).
The automatic distribution workflow uploaded the same validated Forever ZIP to
CurseForge as **Release file 10234952**, currently **Under Review**. The new
CurseForge project still awaits moderator approval before its public listing.
The broader manual client test matrix remains pending.

## Recorded 0.1.0 distribution and configuration

- Source repository: [brandonhenness/OpenMapExploration](https://github.com/brandonhenness/OpenMapExploration).
- Stable tag: **v0.1.0**, exact source `742964f9dbfaffb9dc84a491728e5612603dc757`.
- GitHub Release **479065223** is published with `draft=false` and `prerelease=false`.
- CurseForge project: **1868632**, slug **`openmap-exploration`**; [project URL](https://www.curseforge.com/wow/addons/openmap-exploration).
- Stable [author file receipt](https://authors.curseforge.com/#/projects/1868632/files/10234952): **10234952**, channel **Release**, **1.60.1**, **Under Review**.
- Portal timestamp: **Dec 11, 2026, 6:17 PM America/Los_Angeles** (approximately `2026-12-12T02:17Z`, minute precision).
- The file edit view confirmed the stable release notes, game version and required **OpenMap** dependency (project **1735937**).
- The project has exactly **two files**: the initial Alpha **10233238** and the stable Release **10234952**.
- Original project logo: `branding/curseforge-icon.png`.

The **21,026-byte** stable ZIP has SHA-256
`087dc5cad41d126f92751fe4384f7490283c300a5960da0329d90a222da64141`.
GitHub ZIP/checksum and the CurseForge CDN download were verified byte-identical
to the local archive, and all five members match the tagged source. The stable
[release ledger](releases/0.1.0.json) records the immutable identity and receipt.
The earlier [Alpha ledger](releases/0.1.0-alpha.2.json) is a separate historical upload.

Repository configuration is now enabled:

| Configuration | Verified value |
| --- | --- |
| Secret `CF_API_TOKEN` | Present; token value not recorded |
| Variable `CF_PROJECT_ID` | `1868632` |
| Variable `CF_GAME_VERSION_ID` | `17053` |
| Variable `CF_PUBLISH_ENABLED` | `true` |
| Variable `RELEASE_ENABLED` | `true` |

Authenticated [discovery preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/48918019271)
and [approved-ID preflight](https://github.com/brandonhenness/OpenMapExploration/actions/runs/48918125096)
both passed. They verified **1.60.1**, game-version ID **17053**, and Forever
game-version type **88568**. The token is stored only as a repository secret.

[Branch CI](https://github.com/brandonhenness/OpenMapExploration/actions/runs/48914546841)
and [tag validation](https://github.com/brandonhenness/OpenMapExploration/actions/runs/48914549798)
passed; the initial tag publication job was intentionally skipped while its gate
was false. After configuration, the
[release-published workflow](https://github.com/brandonhenness/OpenMapExploration/actions/runs/48918206258)
completed both validation and publication successfully. Its public
[CurseForge receipt](https://github.com/brandonhenness/OpenMapExploration/releases/download/v0.1.0/curseforge-upload-receipt.json)
confirms file **10234952**. Upload acceptance and CDN availability do not establish
CurseForge moderation approval or public project visibility.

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
SHA-256 sidecar. Only these six members are allowed:

```text
OpenMapExploration/
  OpenMapExploration.toc
  OpenMapShade.lua
  OpenMapAdapter.lua
  OpenMapMenu.lua
  Core.lua
  LICENSE
```

OpenMap and its assets are never included. On a tag push, the publisher validates
the downloaded workflow artifact against the tagged source and checksum again.
It uses the matching `docs/release-notes-VERSION.md` when available (otherwise
the changelog), creates a draft GitHub Release, preserves immutable ZIP and checksum assets,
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

## Maintaining configuration and releasing the next version

The GitHub repository and CurseForge project already exist. Do not create a
duplicate project or reuse another addon's project ID. Keep the dedicated
CurseForge upload token in the repository's `CF_API_TOKEN` secret; never commit,
print or paste the token into release notes. The
[CurseForge API token page](https://authors.curseforge.com/account/api-tokens)
provides token creation and rotation.

If the supported client changes, verify `select(4, GetBuildInfo())`, audit the
OpenMap integration, and run the read-only **CurseForge preflight** workflow.
Approve `CF_GAME_VERSION_ID` only after the exact live type/name/ID mapping is
confirmed. Each upload rechecks that mapping. Keep OpenMap's required dependency
in both `.pkgmeta` and upload metadata.

For a later release, choose an unused semantic version, update its manifest and
changelog, record the actual extent of client testing, validate, commit, then tag
that exact reviewed source. For example, when preparing **0.2.4**:

```powershell
python tools/package.py
lua5.1 tests/run.lua
python -m unittest discover -s tests -p 'test_*.py' -v
python tools/package.py --version v0.2.4 --output dist/OpenMapExploration-v0.2.4-forever.zip
git tag -a v0.2.4 -m 'OpenMap Exploration 0.2.4'
git push origin v0.2.4
```

Published **v0.1.0** is immutable: do not retag it or overwrite its distributed ZIP. Do not move any existing tag or replace an already distributed ZIP. Lua executable
names vary locally; CI uses Lua 5.1, compiles all runtime/test Lua files, and runs
Python 3.14. Tooling supports Python 3.10 or newer. An accepted stable channel does
not imply completion of outstanding combat, performance or compatibility checks.

Inspect Actions, the immutable GitHub ZIP/checksum and confirmed CurseForge file
ID. Confirm channel, Forever mapping and dependency in the author portal, then
compare the downloaded platform archives. Record moderation/public visibility
separately from API acceptance and archive integrity.

For a read-only local version check with the token already in the process
environment, run `python tools/publish.py --list-versions`. Never pass its value
in a command argument or tracked file.

## Publishing a release through GitHub

After the repository gates and CurseForge secret/version mapping are configured,
each newly published GitHub Release distributes automatically. Create its draft
against the intended version tag, attach the validated versioned Forever ZIP and
its generated SHA-256 sidecar, write the release notes, and set the prerelease
flag consistently with the tag before publishing. For a stable next version such as `v0.1.1`, leave prerelease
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
