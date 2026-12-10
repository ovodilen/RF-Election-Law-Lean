import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from validate_coverage import is_official_portal_url, validate


class CoverageTests(unittest.TestCase):
    def setUp(self):
        self.inventory = json.loads((ROOT / "data" / "inventory.json").read_text(encoding="utf-8"))
        self.coverage = json.loads((ROOT / "data" / "coverage.json").read_text(encoding="utf-8"))

    def test_coverage_matches_all_current_laws(self):
        self.assertEqual(
            {record["act_id"] for record in self.coverage["acts"]},
            {act["id"] for act in self.inventory["acts"]},
        )

    def test_only_exact_locator_gaps_are_pending(self):
        pending = {
            record["act_id"]
            for record in self.coverage["acts"]
            if record["stage"] == "locator_pending"
        }
        self.assertEqual(
            pending,
            {
                "tver-referendum-law-26-zo-2007",
                "tver-local-referendum-law-70-zo-2018",
            },
        )

    def test_only_the_two_archived_acts_advance_to_structure_parsed(self):
        stages = {record["act_id"]: record["stage"] for record in self.coverage["acts"]}
        self.assertEqual(stages["fz-67-2002"], "structure_parsed")
        self.assertEqual(stages["tver-code-20-zo-2003"], "structure_parsed")
        for act_id, stage in stages.items():
            if act_id not in {"fz-67-2002", "tver-code-20-zo-2003"}:
                self.assertIn(stage, {"locator_pending", "locator_recorded"})
            self.assertNotIn(stage, {"norms_formalized", "proofs_checked"})
        self.assertEqual(validate(self.inventory, self.coverage), [])

    def test_official_source_urls_reject_nonstandard_and_malformed_ports(self):
        self.assertTrue(is_official_portal_url("https://publication.pravo.gov.ru:443/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("https://publication.pravo.gov.ru:9443/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("https://publication.pravo.gov.ru:bad/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("http://publication.pravo.gov.ru/document/0001202607260020"))

    def test_archived_text_requires_a_real_hash_and_official_source(self):
        record = self.coverage["acts"][0]
        record["stage"] = "text_archived"
        record["structure_artifact"] = None
        record["lean_module"] = None
        record["official_text_artifact"] = {
            "path": "missing.txt",
            "sha256": "0" * 64,
            "source_url": "https://example.com/law",
            "captured_on": "2026-12-10",
            "edition_as_of": "2026-12-10",
        }
        errors = validate(self.inventory, self.coverage)
        self.assertTrue(any("source_url must use an official portal" in error for error in errors))
        self.assertTrue(any("path does not exist" in error for error in errors))

    def test_structure_preview_cannot_be_claimed_as_archived_legal_text(self):
        preview_path = "data/structure-preview/fz-67-2002.json"
        preview_bytes = (ROOT / preview_path).read_bytes()
        record = self.coverage["acts"][0]
        record["stage"] = "text_archived"
        record["structure_artifact"] = None
        record["lean_module"] = None
        record["official_text_artifact"] = {
            "path": preview_path,
            "sha256": hashlib.sha256(preview_bytes).hexdigest(),
            "source_url": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507",
            "captured_on": "2026-12-10",
            "edition_as_of": "2026-07-26",
        }

        errors = validate(self.inventory, self.coverage)
        self.assertTrue(any(
            "cannot use a structure preview as official text" in error
            for error in errors
        ))

    def test_structure_artifact_must_reference_the_exact_archived_source_hash(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            source = b"raw official source response bytes"
            structure = b'{"articles": []}\n'
            (root / "sources").mkdir()
            (root / "parsed").mkdir()
            (root / "sources" / "law.mht").write_bytes(source)
            (root / "parsed" / "law.json").write_bytes(structure)
            source_sha = hashlib.sha256(source).hexdigest()

            record = self.coverage["acts"][0]
            record["stage"] = "structure_parsed"
            record["official_text_artifact"] = {
                "path": "sources/law.mht",
                "sha256": source_sha,
                "source_url": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507",
                "captured_on": "2026-12-10",
                "edition_as_of": "2026-07-26",
            }
            record["structure_artifact"] = {
                "path": "parsed/law.json",
                "sha256": hashlib.sha256(structure).hexdigest(),
                "source_sha256": source_sha,
            }

            self.assertEqual(validate(self.inventory, self.coverage, root=root), [])

            record["structure_artifact"]["source_sha256"] = "0" * 64
            errors = validate(self.inventory, self.coverage, root=root)
            self.assertTrue(any(
                "source_sha256 does not match official_text_artifact.sha256" in error
                for error in errors
            ))

    def test_structure_artifact_requires_source_hash(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "sources").mkdir()
            (root / "parsed").mkdir()
            source = b"raw official source response bytes"
            structure = b'{"articles": []}\n'
            (root / "sources" / "law.mht").write_bytes(source)
            (root / "parsed" / "law.json").write_bytes(structure)

            record = self.coverage["acts"][0]
            record["stage"] = "structure_parsed"
            record["official_text_artifact"] = {
                "path": "sources/law.mht",
                "sha256": hashlib.sha256(source).hexdigest(),
                "source_url": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507",
                "captured_on": "2026-12-10",
                "edition_as_of": "2026-07-26",
            }
            record["structure_artifact"] = {
                "path": "parsed/law.json",
                "sha256": hashlib.sha256(structure).hexdigest(),
            }

            errors = validate(self.inventory, self.coverage, root=root)
            self.assertTrue(any(
                "structure_artifact.source_sha256 must be 64 lowercase hexadecimal characters"
                in error
                for error in errors
            ))

    def test_coverage_rejects_missing_law_record(self):
        self.coverage["acts"].pop()
        self.assertTrue(any(
            "must match the current-law inventory exactly" in error
            for error in validate(self.inventory, self.coverage)
        ))


if __name__ == "__main__":
    unittest.main()
