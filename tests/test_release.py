"""Offline checks for archive integrity and interrupted publication recovery.

Adapted from Brandon Henness's GPL-3.0 Questie Zone Completion tests.
No test makes a network request or publishes an artifact.
"""

import contextlib
import copy
import hashlib
import io
import json
import os
import tempfile
import unittest
import warnings
import zipfile
from pathlib import Path
from unittest.mock import patch

from tools import package, publish


def source(root):
    (root / package.TOC).write_text("\n".join([
        "## Interface: 16001", "## Title: OpenMap Exploration", "## Version: 0.1.0-alpha.1",
        "## Dependencies: OpenMap", "## SavedVariables: OpenMapExplorationDB",
        "OpenMapShade.lua", "OpenMapAdapter.lua", "OpenMapMenu.lua", "Core.lua", "",
    ]), encoding="utf-8")
    (root / "OpenMapShade.lua").write_text("local shade = {}\n", encoding="utf-8")
    (root / "OpenMapAdapter.lua").write_text("local adapter = {}\n", encoding="utf-8")
    (root / "OpenMapMenu.lua").write_text("local menu = {}\n", encoding="utf-8")
    (root / "Core.lua").write_text("local core = {}\n", encoding="utf-8")
    (root / "LICENSE").write_text("Test license\n", encoding="utf-8")
    (root / "secret.env").write_text("never packaged", encoding="utf-8")


class PackageTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        source(self.root)

    def test_channels_are_deliberate(self):
        for tag, channel in [("v1.2.3", "release"), ("v0.1.0-alpha.1", "alpha"), ("v2.0.0-beta.7", "beta")]:
            self.assertEqual(package.release_type(tag), channel)
        for tag in ("v01.0.0", "v1.0.0-rc.1", "v1.0.0-alpha.0", "v1.0.0; echo token", "main", "v1\u0662.0.0"):
            with self.assertRaises(ValueError):
                package.release_type(tag)

    def test_runtime_only_and_reproducible_across_line_endings(self):
        first, second = self.root / "a.zip", self.root / "b.zip"
        package.build(self.root, first, "v0.1.0-beta.1")
        (self.root / "OpenMapAdapter.lua").write_bytes(b"local adapter = {}\r\n")
        package.build(self.root, second, "v0.1.0-beta.1")
        self.assertEqual(first.read_bytes(), second.read_bytes())
        contents = package.validate_zip(first, self.root, "v0.1.0-beta.1")
        self.assertEqual(set(contents), {f"{package.ADDON}/{name}" for name in [package.TOC, "Core.lua", "OpenMapShade.lua", "OpenMapAdapter.lua", "OpenMapMenu.lua", "LICENSE"]})
        self.assertIn(b"## Version: 0.1.0-beta.1", contents[package.ADDON + "/" + package.TOC])

    def test_extra_missing_traversal_and_duplicate_archive_entries_fail_closed(self):
        for entry in [package.ADDON + "/secret.env", package.ADDON + "/../LICENSE", "OpenMap/Map.lua", package.ADDON + "/Core.lua"]:
            archive = self.root / "extra.zip"
            package.build(self.root, archive)
            with warnings.catch_warnings():
                warnings.simplefilter("ignore", UserWarning)
                with zipfile.ZipFile(archive, "a") as zipped:
                    zipped.writestr(entry, "not runtime")
            with self.assertRaisesRegex(ValueError, "unexpected"):
                package.validate_zip(archive, self.root)
        with zipfile.ZipFile(archive, "w") as zipped:
            zipped.writestr(package.ADDON + "/Core.lua", "local core = {}\n")
        with self.assertRaisesRegex(ValueError, "Missing archive entries"):
            package.validate_zip(archive, self.root)

    def test_modified_runtime_file_is_rejected(self):
        archive = self.root / "modified.zip"
        package.build(self.root, archive)
        (self.root / "Core.lua").write_text("error('changed')\n", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "differs"):
            package.validate_zip(archive, self.root)

    def test_manifest_contract(self):
        toc = self.root / package.TOC
        original = toc.read_text(encoding="utf-8")
        changes = [("16001", "11508"), ("Dependencies: OpenMap", "OptionalDeps: OpenMap"),
                   ("Dependencies: OpenMap", "Dependencies: OpenMap, Questie"),
                   ("OpenMapExplorationDB", "OpenMapDB"), ("SavedVariables:", "SavedVariablesPerCharacter:"),
                   ("OpenMapAdapter.lua", "../OpenMapAdapter.lua"), ("OpenMapAdapter.lua", "./OpenMapAdapter.lua"),
                   ("OpenMapAdapter.lua\nOpenMapMenu.lua\nCore.lua", "OpenMapMenu.lua\nOpenMapAdapter.lua\nCore.lua"),
                   ("OpenMapMenu.lua\n", ""),
                   ("Core.lua", "Core.lua\nCore.lua"), ("## Version:", "## Interface: 16001\n## Version:")]
        for old, new in changes:
            with self.subTest(change=new):
                toc.write_text(original.replace(old, new), encoding="utf-8")
                with self.assertRaises(ValueError):
                    package.validate_source(self.root)
        toc.write_text(original, encoding="utf-8")

    def test_missing_or_empty_source_files_fail(self):
        path = self.root / "Core.lua"
        path.unlink()
        with self.assertRaises(ValueError):
            package.validate_source(self.root)
        path.touch()
        with self.assertRaises(ValueError):
            package.validate_source(self.root)

    def test_bigwigs_normalization_matches_local_bytes(self):
        original, normalized, local = [self.root / name for name in ("original.zip", "normal.zip", "local.zip")]
        package.build(self.root, original)
        with self.assertRaisesRegex(ValueError, "differs"):
            package.validate_zip(original, self.root, "v0.1.0-beta.1")
        package.build(self.root, normalized, "v0.1.0-beta.1", source_zip=original)
        package.build(self.root, local, "v0.1.0-beta.1")
        self.assertEqual(normalized.read_bytes(), local.read_bytes())

    def test_checksum_matches_exact_bytes(self):
        archive = self.root / "addon.zip"
        digest = package.build(self.root, archive)
        self.assertEqual(digest, hashlib.sha256(archive.read_bytes()).hexdigest())
        self.assertEqual(archive.with_suffix(".zip.sha256").read_text(), f"{digest}  addon.zip\n")

    def test_tag_source_identity_and_modifications(self):
        def git_result(arguments, **kwargs):
            if "diff" in arguments:
                return ""
            return "abc123\n"
        with patch("tools.package.subprocess.check_output", side_effect=git_result):
            package.validate_tag_source(self.root, "v0.1.0-alpha.1", "abc123")
            with self.assertRaises(ValueError):
                package.validate_tag_source(self.root, "v0.1.0", "different")
            with self.assertRaises(ValueError):
                package.validate_tag_source(self.root, "0.1.0")
        with patch("tools.package.subprocess.check_output", side_effect=["abc123", "abc123", "Core.lua"]):
            with self.assertRaisesRegex(ValueError, "modifications"):
                package.validate_tag_source(self.root, "v0.1.0")


class FakeGitHub:
    def __init__(self):
        self.stored = {}
        self.created = False
        self.finished = False
        self.fail_receipt = False
        self.fail_finish = False

    def release(self, tag, changelog, channel):
        self.created = True
        return {"id": 1, "tag_name": tag}

    def find_asset(self, release, name):
        return {"name": name} if name in self.stored else None

    def read_asset(self, asset):
        return self.stored[asset["name"]]

    def api(self, path):
        return published_release()

    def assets(self, release):
        return [{"name": name} for name in self.stored]

    def put_asset(self, release, name, data, content_type="application/json", *, exclusive=False):
        if self.fail_receipt and name.endswith("receipt.json"):
            raise RuntimeError("Simulated GitHub interruption")
        if name in self.stored and (exclusive or self.stored[name] != data):
            raise RuntimeError("Immutable asset collision")
        self.stored[name] = data

    def finish(self, release, channel):
        if self.fail_finish:
            raise RuntimeError("Simulated GitHub finalize interruption")
        self.finished = True


class PublisherTests(unittest.TestCase):
    VERSIONS = [{"id": 17053, "gameVersionTypeID": 88568, "name": "1.60.1"}]

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.archive = Path(self.temp.name) / "OpenMapExploration-v0.1.0-forever.zip"
        self.archive.write_bytes(b"exact validated zip bytes")
        self.github = FakeGitHub()
        self.posts = []
        self.response = {"id": 42}
        self.output = contextlib.redirect_stdout(io.StringIO())
        self.output.__enter__()
        self.addCleanup(self.output.__exit__, None, None, None)

    def transport(self, url, **kwargs):
        if kwargs.get("method", "GET") == "POST":
            self.posts.append((url, kwargs))
            return self.response
        return copy.deepcopy(self.VERSIONS)

    def run_publish(self):
        with patch("tools.publish.request", side_effect=self.transport):
            publish.publish(self.github, "v0.1.0", self.archive, "Release notes", cf_token="secret",
                            cf_project=123, cf_version=17053)

    def test_same_artifact_required_openmap_relation_and_confirmed_rerun(self):
        self.run_publish()
        self.run_publish()
        self.assertEqual(len(self.posts), 1)
        self.assertIn(self.archive.read_bytes(), self.posts[0][1]["data"])
        self.assertIn(b'"slug": "openmap"', self.posts[0][1]["data"])
        self.assertIn(b'"type": "requiredDependency"', self.posts[0][1]["data"])
        self.assertNotIn(b'"slug": "questie"', self.posts[0][1]["data"])
        self.assertEqual(self.github.stored[self.archive.name], self.archive.read_bytes())
        receipt = json.loads(self.github.stored["curseforge-upload-receipt.json"])
        self.assertEqual(receipt["fileID"], 42)
        self.assertEqual(receipt["identity"]["sha256"], hashlib.sha256(self.archive.read_bytes()).hexdigest())
        self.assertTrue(self.github.finished)

    def test_ambiguous_response_prevents_reupload(self):
        self.response = {}
        with self.assertRaisesRegex(RuntimeError, "did not confirm"):
            self.run_publish()
        with self.assertRaisesRegex(RuntimeError, "intent exists"):
            self.run_publish()
        self.assertEqual(len(self.posts), 1)
        self.assertFalse(self.github.finished)

    def test_receipt_write_failure_prevents_duplicate(self):
        self.github.fail_receipt = True
        with self.assertRaisesRegex(RuntimeError, "interruption"):
            self.run_publish()
        self.github.fail_receipt = False
        with self.assertRaisesRegex(RuntimeError, "intent exists"):
            self.run_publish()
        self.assertEqual(len(self.posts), 1)

    def test_finalize_failure_can_resume_without_uploading_twice(self):
        self.github.fail_finish = True
        with self.assertRaisesRegex(RuntimeError, "interruption"):
            self.run_publish()
        self.github.fail_finish = False
        self.run_publish()
        self.assertEqual(len(self.posts), 1)

    def test_changed_artifact_is_never_overwritten(self):
        self.run_publish()
        self.archive.write_bytes(b"different artifact")
        with self.assertRaisesRegex(RuntimeError, "collision"):
            self.run_publish()
        self.assertEqual(len(self.posts), 1)

    def test_receipt_identity_mismatch_fails(self):
        self.run_publish()
        receipt = json.loads(self.github.stored["curseforge-upload-receipt.json"])
        receipt["identity"]["projectID"] = 999
        self.github.stored["curseforge-upload-receipt.json"] = json.dumps(receipt).encode()
        with self.assertRaisesRegex(RuntimeError, "does not match"):
            self.run_publish()
        self.assertEqual(len(self.posts), 1)

    def test_forever_mapping_must_be_exact_unique_and_approved(self):
        for versions, approved in [([], 17053), (self.VERSIONS * 2, 17053), (self.VERSIONS, 999),
                                   (self.VERSIONS, True), ([{"id": 17053, "gameVersionTypeID": 517, "name": "1.60.1"}], 17053)]:
            with self.assertRaises(ValueError):
                publish.forever_version(versions, approved)
        self.assertEqual(publish.forever_version(self.VERSIONS, 17053)["id"], 17053)

    def test_disabled_curseforge_uses_no_network(self):
        with patch("tools.publish.request") as network:
            publish.publish(self.github, "v0.1.0-beta.1", self.archive, "Notes")
            network.assert_not_called()
        self.assertNotIn("curseforge-upload-intent.json", self.github.stored)

    def test_incomplete_configuration_fails_before_github_mutation(self):
        with self.assertRaises(ValueError):
            publish.publish(self.github, "v0.1.0", self.archive, "Notes", cf_project=0)
        self.assertFalse(self.github.created)

    def test_exclusive_intent_creation_never_reuses_existing_intent(self):
        github = publish.GitHub("owner/repository", "secret")
        with patch.object(github, "find_asset") as find, patch("tools.publish.request", side_effect=RuntimeError("HTTP 422")):
            with self.assertRaisesRegex(RuntimeError, "422"):
                github.put_asset({"id": 1}, "curseforge-upload-intent.json", b"{}", exclusive=True)
            find.assert_not_called()

    def test_invalid_version_response_fails_before_publication(self):
        with patch("tools.publish.request", return_value={"errorMessage": "not a version list"}):
            with self.assertRaisesRegex(ValueError, "game-version list"):
                publish.publish(self.github, "v0.1.0", self.archive, "Notes", cf_token="secret", cf_project=123, cf_version=17053)
        self.assertFalse(self.github.created)

    def test_main_requires_explicit_release_gate_and_version_tag(self):
        arguments = ["publish.py", "--tag", "v0.1.0", "--archive", str(self.archive)]
        with patch("sys.argv", arguments), patch.dict(os.environ, {}, clear=True):
            with self.assertRaisesRegex(ValueError, "disabled"):
                publish.main()
        with patch("sys.argv", arguments), patch.dict(os.environ, {"RELEASE_ENABLED": "true"}, clear=True):
            with self.assertRaisesRegex(ValueError, "version tag ref"):
                publish.main()

    def test_main_refuses_a_changed_checksum_before_publication(self):
        root = Path(self.temp.name)
        source(root)
        package.build(root, self.archive, "v0.1.0")
        self.archive.with_suffix(".zip.sha256").write_text("wrong checksum\n")
        arguments = ["publish.py", "--tag", "v0.1.0", "--archive", str(self.archive), "--root", str(root)]
        environment = {"RELEASE_ENABLED": "true", "GITHUB_REF": "refs/tags/v0.1.0", "GITHUB_EVENT_NAME": "push"}
        with patch("sys.argv", arguments), patch.dict(os.environ, environment, clear=True), patch("tools.publish.validate_tag_source"), patch("tools.publish.publish") as mutation:
            with self.assertRaisesRegex(ValueError, "Checksum"):
                publish.main()
            mutation.assert_not_called()


def published_release(tag="v0.1.0"):
    return {"id": 17, "tag_name": tag, "draft": False, "prerelease": package.release_type(tag) != "release",
            "published_at": "2026-12-12T01:00:00Z", "body": "Actual GitHub release notes"}


class PublishedReleaseTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        source(self.root)
        self.archive = self.root / "OpenMapExploration-v0.1.0-forever.zip"
        package.build(self.root, self.archive, "v0.1.0")
        self.github = FakeGitHub()
        self.github.stored[self.archive.name] = self.archive.read_bytes()
        self.github.stored[self.archive.name + ".sha256"] = self.archive.with_suffix(".zip.sha256").read_bytes()

    def test_download_uses_exact_existing_bytes_and_checks_source(self):
        downloaded = publish.download_release(self.github, 17, "v0.1.0", self.root, self.root / "download")
        self.assertEqual(downloaded.read_bytes(), self.archive.read_bytes())
        self.assertFalse(self.github.created)
        self.assertFalse(self.github.finished)

    def test_missing_or_modified_release_assets_stop_distribution(self):
        checksum = self.archive.name + ".sha256"
        valid = self.github.stored[checksum]
        self.github.stored.pop(checksum)
        with self.assertRaisesRegex(ValueError, "exactly one"):
            publish.download_release(self.github, 17, "v0.1.0", self.root, self.root / "download")
        self.github.stored[checksum] = b"wrong checksum\n"
        with self.assertRaisesRegex(ValueError, "Checksum"):
            publish.download_release(self.github, 17, "v0.1.0", self.root, self.root / "download")
        self.github.stored[checksum] = valid
        (self.root / "Core.lua").write_text("error('changed source')\n")
        with self.assertRaisesRegex(ValueError, "differs"):
            publish.download_release(self.github, 17, "v0.1.0", self.root, self.root / "download")

    def test_release_identity_and_channel_must_match(self):
        for field, value in [("id", 0), ("tag_name", "v0.2.0"), ("draft", True), ("prerelease", True), ("published_at", None)]:
            release = published_release()
            release[field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                publish.validate_published_release(release, "v0.1.0")
        self.assertEqual(publish.validate_published_release(published_release("v0.1.0-beta.1"), "v0.1.0-beta.1")["id"], 17)

    def test_event_requires_own_published_release_and_exact_ref(self):
        event_path = self.root / "event.json"
        event = {"action": "published", "repository": {"full_name": "owner/addon"}, "release": published_release()}
        environment = {"GITHUB_REF": "refs/tags/v0.1.0", "GITHUB_EVENT_NAME": "release",
                       "GITHUB_REPOSITORY": "owner/addon", "GITHUB_EVENT_PATH": str(event_path)}
        event_path.write_text(json.dumps(event))
        with patch.dict(os.environ, environment, clear=True):
            self.assertEqual(publish.publishing_event("v0.1.0"), 17)
        for action, repository in [("edited", "owner/addon"), ("published", "someone/else")]:
            event["action"], event["repository"]["full_name"] = action, repository
            event_path.write_text(json.dumps(event))
            with patch.dict(os.environ, environment, clear=True), self.assertRaises(ValueError):
                publish.publishing_event("v0.1.0")
        environment["GITHUB_REF"] = "refs/heads/main"
        with patch.dict(os.environ, environment, clear=True), self.assertRaises(ValueError):
            publish.publishing_event("v0.1.0")

    def test_published_event_skips_confirmed_tag_upload_without_republishing_github(self):
        posts = []
        def transport(url, **kwargs):
            if kwargs.get("method") == "POST":
                posts.append(kwargs)
                return {"id": 42}
            return copy.deepcopy(PublisherTests.VERSIONS)
        with patch("tools.publish.request", side_effect=transport), contextlib.redirect_stdout(io.StringIO()):
            publish.publish(self.github, "v0.1.0", self.archive, "Notes", cf_token="secret", cf_project=123, cf_version=17053)
            self.github.created = self.github.finished = False
            publish.publish(self.github, "v0.1.0", self.archive, "Actual release notes", cf_token="secret",
                            cf_project=123, cf_version=17053, existing_release=published_release())
        self.assertEqual(len(posts), 1)
        self.assertFalse(self.github.created)
        self.assertFalse(self.github.finished)

    def test_tag_and_published_event_share_ambiguous_upload_guard(self):
        posts = []
        def transport(url, **kwargs):
            if kwargs.get("method") == "POST":
                posts.append(kwargs)
                return {}
            return copy.deepcopy(PublisherTests.VERSIONS)
        with patch("tools.publish.request", side_effect=transport):
            with self.assertRaisesRegex(RuntimeError, "did not confirm"):
                publish.publish(self.github, "v0.1.0", self.archive, "Notes", cf_token="secret", cf_project=123, cf_version=17053)
            with self.assertRaisesRegex(RuntimeError, "intent exists"):
                publish.publish(self.github, "v0.1.0", self.archive, "Notes", cf_token="secret", cf_project=123,
                                cf_version=17053, existing_release=published_release())
        self.assertEqual(len(posts), 1)

    def test_published_main_uses_live_release_notes_and_existing_identity(self):
        notes = self.root / "docs" / "release-notes-0.1.0.md"
        notes.parent.mkdir()
        notes.write_text("Local version notes must not replace the published description", encoding="utf-8")
        event_path = self.root / "event.json"
        event_path.write_text(json.dumps({"action": "published", "repository": {"full_name": "owner/addon"},
                                          "release": published_release()}))
        arguments = ["publish.py", "--tag", "v0.1.0", "--archive", str(self.archive), "--root", str(self.root)]
        environment = {"RELEASE_ENABLED": "true", "GITHUB_REF": "refs/tags/v0.1.0", "GITHUB_EVENT_NAME": "release",
                       "GITHUB_REPOSITORY": "owner/addon", "GITHUB_EVENT_PATH": str(event_path), "GITHUB_TOKEN": "fake"}
        with patch("sys.argv", arguments), patch.dict(os.environ, environment, clear=True), patch("tools.publish.validate_tag_source"), patch("tools.publish.GitHub", return_value=self.github), patch("tools.publish.publish") as distribution:
            publish.main()
        self.assertEqual(distribution.call_args.args[3], "Actual GitHub release notes")
        self.assertEqual(distribution.call_args.kwargs["existing_release"]["id"], 17)

    def test_tag_main_prefers_version_notes_and_falls_back_to_changelog(self):
        changelog = self.root / "CHANGELOG.md"
        changelog.write_text("Complete changelog with historical releases", encoding="utf-8")
        notes = self.root / "docs" / "release-notes-0.1.0.md"
        arguments = ["publish.py", "--tag", "v0.1.0", "--archive", str(self.archive), "--root", str(self.root)]
        environment = {"RELEASE_ENABLED": "true", "GITHUB_REF": "refs/tags/v0.1.0", "GITHUB_EVENT_NAME": "push",
                       "GITHUB_REPOSITORY": "owner/addon", "GITHUB_TOKEN": "fake"}
        for specific in (False, True):
            if specific:
                notes.parent.mkdir()
                notes.write_text("Only this version's release notes", encoding="utf-8")
            with self.subTest(specific=specific), patch("sys.argv", arguments), patch.dict(os.environ, environment, clear=True), patch("tools.publish.validate_tag_source"), patch("tools.publish.GitHub", return_value=self.github), patch("tools.publish.publish") as distribution:
                publish.main()
            self.assertEqual(distribution.call_args.args[3], (notes if specific else changelog).read_text(encoding="utf-8"))
            self.assertIsNone(distribution.call_args.kwargs["existing_release"])

    def test_existing_checksum_sidecar_bytes_are_preserved(self):
        checksum = self.archive.with_suffix(".zip.sha256")
        checksum.write_bytes(checksum.read_bytes().replace(b"\n", b"\r\n"))
        self.github.stored[self.archive.name + ".sha256"] = checksum.read_bytes()
        with contextlib.redirect_stdout(io.StringIO()):
            publish.publish(self.github, "v0.1.0", self.archive, "Notes", existing_release=published_release())
        self.assertEqual(self.github.stored[self.archive.name + ".sha256"], checksum.read_bytes())
        self.assertFalse(self.github.created)
        self.assertFalse(self.github.finished)


if __name__ == "__main__":
    unittest.main()
