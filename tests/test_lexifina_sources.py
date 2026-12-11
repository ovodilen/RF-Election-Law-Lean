import hashlib
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "data" / "upstream-source-manifest.json"


class LexifinaSourceArchiveTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(MANIFEST.read_text(encoding="utf-8"))

    def test_source_repositories_are_pinned_to_commits(self):
        repositories = {item["repository"]: item for item in self.data["source_repositories"]}
        self.assertEqual(set(repositories), {"lexifina/russia-law", "lexifina/russia-tver-law"})
        for item in repositories.values():
            self.assertRegex(item["head_commit"], r"^[0-9a-f]{40}$")
            self.assertEqual(item["branch"], "main")

    def test_every_archived_file_is_byte_identical_to_its_upstream_git_blob(self):
        for item in self.data["files"]:
            path = ROOT / item["archive_path"]
            self.assertTrue(path.is_file(), item["id"])
            content = path.read_bytes()
            git_object = b"blob " + str(len(content)).encode("ascii") + b"\0" + content
            actual = hashlib.sha1(git_object).hexdigest()
            self.assertEqual(actual, item["upstream_blob_sha1"], item["id"])
            self.assertRegex(item["upstream_source_commit_sha"], r"^[0-9a-f]{40}$")

    def test_tver_catalogue_entries_are_never_labelled_legal_text(self):
        entries = [item for item in self.data["files"] if item["upstream_repository"] == "lexifina/russia-tver-law"]
        self.assertEqual(len(entries), 2)
        for item in entries:
            self.assertEqual(item["kind"], "catalogue_metadata_not_legal_text")
            self.assertEqual(item["temporal_status"], "metadata_only_not_a_legal_text")

    def test_2028_amendments_are_separate_from_text_in_force_in_2026(self):
        entries = {item["id"]: item for item in self.data["files"]}
        self.assertEqual(entries["federal-2025-33fz-art91-current"]["temporal_status"], "in_force_on_2026-12-11")
        self.assertEqual(entries["federal-2025-33fz-art91-future"]["temporal_status"], "effective_from_2028-01-01")
        self.assertNotEqual(entries["federal-2025-33fz-art91-current"]["upstream_blob_sha1"], entries["federal-2025-33fz-art91-future"]["upstream_blob_sha1"])

    def test_missing_primary_texts_are_explicit(self):
        missing = {item["act_id"] for item in self.data["missing_primary_texts"]}
        self.assertTrue({"fz-67-2002", "fz-19-2003", "fkz-5-2004-referendum", "fz-20-2003-gas-vybory", "tver-code-20-zo-2003", "tver-referendum-law-26-zo-2007"}.issubset(missing))


if __name__ == "__main__":
    unittest.main()
