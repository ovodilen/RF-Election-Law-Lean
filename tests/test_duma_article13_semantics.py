import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from legal_sources import is_permitted_legal_source_url


class DumaArticle13SemanticsTests(unittest.TestCase):
    def test_article_excerpt_has_permitted_source_and_verified_archive_hash(self):
        manifest = json.loads(
            (ROOT / "data" / "duma-2014-20fz-article-13-source.json").read_text(
                encoding="utf-8"
            )
        )
        archive_path = ROOT / manifest["archive"]["path"]
        archive_bytes = archive_path.read_bytes()

        self.assertEqual(manifest["act_id"], "fz-20-2014-gd")
        self.assertEqual(manifest["article"], 13)
        self.assertEqual(manifest["source_provider"], "consultant.ru")
        self.assertEqual(manifest["source_class"], "permitted_reference_text")
        self.assertTrue(is_permitted_legal_source_url(manifest["source_url"]))
        self.assertEqual(
            hashlib.sha256(archive_bytes).hexdigest(),
            manifest["archive"]["sha256"],
        )
        self.assertFalse(manifest["archive"]["raw_response_archived"])

    def test_lean_quote_is_the_complete_article_text_not_a_prefix(self):
        expected = (
            "Федеральный избирательный округ включает в себя всю территорию "
            "Российской Федерации. Избиратели, проживающие за пределами "
            "территории Российской Федерации, считаются приписанными к "
            "федеральному избирательному округу."
        )
        source = (
            ROOT
            / "sources"
            / "federal"
            / "2014-20-FZ"
            / "article-13-2026-05-02.md"
        ).read_text(encoding="utf-8")
        lean = (
            ROOT / "RFElectionLaw" / "Duma" / "Article13.lean"
        ).read_text(encoding="utf-8")

        self.assertIn(expected, source)
        self.assertIn(f'quote := "{expected}"', lean)

    def test_executable_model_uses_the_shared_kernel_and_input_assumptions(self):
        semantics = (
            ROOT / "RFElectionLaw" / "Duma" / "Article13Semantics.lean"
        ).read_text(encoding="utf-8")

        self.assertIn("import RFElectionLaw.Semantics.Core", semantics)
        self.assertIn("theorem article13_complete", semantics)
        self.assertIn(
            "theorem overseas_elector_is_deemed_assigned_to_federal_district",
            semantics,
        )
        self.assertIn("theorem non_elector_is_outside_article13_domain", semantics)
        self.assertIn("case.isElector", semantics)
        self.assertIn("case.residence", semantics)

    def test_article_excerpt_does_not_promote_the_whole_act_coverage_stage(self):
        coverage = json.loads(
            (ROOT / "data" / "coverage.json").read_text(encoding="utf-8")
        )
        record = next(
            row for row in coverage["acts"] if row["act_id"] == "fz-20-2014-gd"
        )
        self.assertEqual(record["stage"], "locator_recorded")
        manifest = json.loads(
            (ROOT / "data" / "duma-2014-20fz-article-13-source.json").read_text(
                encoding="utf-8"
            )
        )
        self.assertIn("article-level excerpt only", manifest["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
