import hashlib
import io
import json
import os
import sys
import tempfile
import unittest
from unittest.mock import patch
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from legal_sources import is_permitted_legal_source_url
import validate_coverage
from validate_coverage import imported_lean_modules, is_official_portal_url, validate


class CoverageTests(unittest.TestCase):
    def setUp(self):
        self.inventory = json.loads((ROOT / "data" / "inventory.json").read_text(encoding="utf-8"))
        self.coverage = json.loads((ROOT / "data" / "coverage.json").read_text(encoding="utf-8"))

    def proofs_checked_fixture(self, root):
        for other in self.coverage["acts"][1:]:
            if other["stage"] == "text_archived":
                other["stage"] = "locator_recorded"
                other["official_text_artifact"] = None

        (root / "sources").mkdir()
        (root / "parsed").mkdir()
        (root / "RFElectionLaw").mkdir()
        source = b"official source bytes for proof evidence test"
        structure = b'{"article": 1}\n'
        module = "import RFElectionLaw.LegalNorm\n\ntheorem example_proof : True := by trivial\n"
        (root / "sources" / "law.mht").write_bytes(source)
        (root / "parsed" / "law.json").write_bytes(structure)
        (root / "RFElectionLaw" / "Example.lean").write_text(module, encoding="utf-8")
        (root / "RFElectionLaw.lean").write_text(
            "import RFElectionLaw.Example\n", encoding="utf-8"
        )

        record = self.coverage["acts"][0]
        record["stage"] = "proofs_checked"
        source_sha = hashlib.sha256(source).hexdigest()
        record["official_text_artifact"] = {
            "path": "sources/law.mht",
            "sha256": source_sha,
            "source_url": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507",
            "captured_on": "2026-12-22",
            "edition_as_of": "2026-07-26",
        }
        record["structure_artifact"] = {
            "path": "parsed/law.json",
            "sha256": hashlib.sha256(structure).hexdigest(),
            "source_sha256": source_sha,
        }
        record["lean_module"] = "RFElectionLaw/Example.lean"
        record["proof_evidence"] = {
            "checked_commit": "a" * 40,
            "checked_at": "2026-12-22",
            "workflow_run_id": 123456,
            "workflow_url": "https://github.com/ovodilen/RF-Election-Law-Lean/actions/runs/123456",
            "workflow_conclusion": "success",
            "lean_target": "RFElectionLaw",
            "theorems": [
                {"module": "RFElectionLaw/Example.lean", "name": "example_proof"}
            ],
        }
        return record

    def test_consultant_and_garant_archives_require_provider_and_source_class(self):
        for provider, url in (
            ("consultant.ru", "https://www.consultant.ru/document/cons_doc_LAW_533418/"),
            ("garant.ru", "https://base.garant.ru/16310426/"),
        ):
            with tempfile.TemporaryDirectory() as temporary:
                root = Path(temporary)
                record = self.proofs_checked_fixture(root)
                record["official_text_artifact"]["source_url"] = url
                record["official_text_artifact"]["source_provider"] = provider
                record["official_text_artifact"]["source_class"] = "permitted_reference_text"
                self.assertEqual(validate(self.inventory, self.coverage, root=root), [])

                record["official_text_artifact"].pop("source_provider")
                errors = validate(self.inventory, self.coverage, root=root)
                self.assertTrue(any("source_provider must match" in error for error in errors))

    def test_archived_text_source_url_uses_only_approved_providers(self):
        for url in (
            "https://publication.pravo.gov.ru/document/0001202605020015",
            "https://www.consultant.ru/document/cons_doc_LAW_533418/",
            "https://base.garant.ru/16310426/",
        ):
            self.assertTrue(is_permitted_legal_source_url(url), url)
        for url in (
            "https://www.gb-dnr.ru/normative-base/detail/2763",
            "https://www.zsto.ru/",
            "https://projects.tverlib.ru/",
        ):
            self.assertFalse(is_permitted_legal_source_url(url), url)

    def test_proofs_checked_requires_auditable_ci_and_theorem_evidence(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self.proofs_checked_fixture(root)
            self.assertEqual(validate(self.inventory, self.coverage, root=root), [])

    def test_import_graph_tracks_every_module_on_an_import_line(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "RFElectionLaw").mkdir()
            (root / "RFElectionLaw" / "One.lean").write_text("", encoding="utf-8")
            (root / "RFElectionLaw" / "Two.lean").write_text("", encoding="utf-8")
            (root / "RFElectionLaw" / "Ghost.lean").write_text("", encoding="utf-8")
            (root / "RFElectionLaw.lean").write_text(
                "/- example import\nimport RFElectionLaw.Ghost\n-/\n"
                "-- import RFElectionLaw.Ghost\n"
                "import RFElectionLaw.One RFElectionLaw.Two\n",
                encoding="utf-8",
            )
            reachable = imported_lean_modules(root)
            self.assertIn("RFElectionLaw.One", reachable)
            self.assertIn("RFElectionLaw.Two", reachable)
            self.assertNotIn("RFElectionLaw.Ghost", reachable)

    def test_proofs_checked_rejects_theorem_module_outside_root_imports(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self.proofs_checked_fixture(root)
            (root / "RFElectionLaw.lean").write_text("", encoding="utf-8")
            errors = validate(self.inventory, self.coverage, root=root)
            self.assertTrue(any(
                "module is not imported by the RFElectionLaw root" in error
                for error in errors
            ))

    def test_remote_proof_evidence_requires_main_ci_and_root_build(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self.proofs_checked_fixture(root)
            run = {
                "head_sha": "a" * 40,
                "status": "completed",
                "conclusion": "success",
                "html_url": "https://github.com/ovodilen/RF-Election-Law-Lean/actions/runs/123456",
                "path": ".github/workflows/ci.yml",
                "event": "push",
                "head_branch": "main",
            }
            jobs = {"jobs": [
                {"name": "Lean root build", "status": "completed", "conclusion": "success"}
            ]}
            responses = [
                io.BytesIO(json.dumps(run).encode("utf-8")),
                io.BytesIO(json.dumps(jobs).encode("utf-8")),
            ]
            with patch.dict(os.environ, {"GITHUB_TOKEN": "read-only-test-token"}):
                with patch.object(validate_coverage, "urlopen", side_effect=responses):
                    errors = validate(
                        self.inventory, self.coverage, root=root, verify_remote=True
                    )
            self.assertEqual(errors, [])

    def test_remote_proof_evidence_rejects_unrelated_or_incomplete_ci(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self.proofs_checked_fixture(root)
            run = {
                "head_sha": "a" * 40,
                "status": "completed",
                "conclusion": "success",
                "html_url": "https://github.com/ovodilen/RF-Election-Law-Lean/actions/runs/123456",
                "path": ".github/workflows/other.yml",
                "event": "push",
                "head_branch": "main",
            }
            jobs = {"jobs": [
                {"name": "Lean source preparation", "status": "completed", "conclusion": "success"}
            ]}
            responses = [
                io.BytesIO(json.dumps(run).encode("utf-8")),
                io.BytesIO(json.dumps(jobs).encode("utf-8")),
            ]
            with patch.dict(os.environ, {"GITHUB_TOKEN": "read-only-test-token"}):
                with patch.object(validate_coverage, "urlopen", side_effect=responses):
                    errors = validate(
                        self.inventory, self.coverage, root=root, verify_remote=True
                    )
            self.assertTrue(any("repository CI workflow" in error for error in errors))
            self.assertTrue(any("successful Lean root build job" in error for error in errors))

    def test_proofs_checked_rejects_missing_evidence(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            record = self.proofs_checked_fixture(root)
            record.pop("proof_evidence")
            errors = validate(self.inventory, self.coverage, root=root)
            self.assertTrue(any("must provide proof_evidence" in error for error in errors))

    def test_proofs_checked_rejects_failed_run_and_unknown_theorem(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            record = self.proofs_checked_fixture(root)
            record["proof_evidence"]["workflow_conclusion"] = "failure"
            record["proof_evidence"]["theorems"][0]["name"] = "missing_theorem"
            errors = validate(self.inventory, self.coverage, root=root)
            self.assertTrue(any("workflow_conclusion must be success" in error for error in errors))
            self.assertTrue(any("is not declared as a theorem" in error for error in errors))

    def test_coverage_snapshot_date_matches_inventory(self):
        self.assertEqual(self.coverage["as_of"], "2026-12-23")
        inventory = json.loads((ROOT / "data" / "inventory.json").read_text(encoding="utf-8"))
        self.assertEqual(self.coverage["as_of"], inventory["inventory_as_of"])

    def test_coverage_is_whole_act_and_does_not_hide_partial_models(self):
        self.assertEqual(self.coverage["measurement_unit"], "whole_act")
        self.assertFalse(self.coverage["partial_formalizations"]["counted_in_whole_act_stage"])
        self.assertEqual(self.coverage["partial_formalizations"]["index"], "results/README.md")
        self.assertEqual(
            next(row for row in self.coverage["acts"] if row["act_id"] == "fz-67-2002")["stage"],
            "locator_recorded",
        )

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
        self.assertEqual(pending, {"tver-referendum-law-26-zo-2007"})

    def test_only_texts_with_archived_artifacts_are_claimed_as_archived(self):
        archived = {
            record["act_id"]
            for record in self.coverage["acts"]
            if record["stage"] == "text_archived"
        }
        self.assertEqual(archived, set())
        self.assertTrue(all(record["structure_artifact"] is None for record in self.coverage["acts"]))
        self.assertTrue(all(record["lean_module"] is None for record in self.coverage["acts"]))
        self.assertEqual(validate(self.inventory, self.coverage), [])

    def test_official_source_urls_reject_nonstandard_and_malformed_ports(self):
        self.assertTrue(is_official_portal_url("https://publication.pravo.gov.ru:443/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("https://publication.pravo.gov.ru:9443/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("https://publication.pravo.gov.ru:bad/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("http://publication.pravo.gov.ru/document/0001202607260020"))

    def test_archived_text_requires_a_real_hash_and_approved_source(self):
        record = self.coverage["acts"][0]
        record["stage"] = "text_archived"
        record["official_text_artifact"] = {
            "path": "missing.txt",
            "sha256": "0" * 64,
            "source_url": "https://example.com/law",
            "captured_on": "2026-12-10",
            "edition_as_of": "2026-12-10",
        }
        errors = validate(self.inventory, self.coverage)
        self.assertTrue(any("source_url must use pravo.gov.ru, consultant.ru or garant.ru" in error for error in errors))
        self.assertTrue(any("path does not exist" in error for error in errors))

    def test_structure_preview_cannot_be_claimed_as_archived_legal_text(self):
        preview_path = "data/structure-preview/fz-67-2002.json"
        preview_bytes = (ROOT / preview_path).read_bytes()
        record = self.coverage["acts"][0]
        record["stage"] = "text_archived"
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
            for other in self.coverage["acts"][1:]:
                if other["stage"] == "text_archived":
                    other["stage"] = "locator_recorded"
                    other["official_text_artifact"] = None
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
            for other in self.coverage["acts"][1:]:
                if other["stage"] == "text_archived":
                    other["stage"] = "locator_recorded"
                    other["official_text_artifact"] = None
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
