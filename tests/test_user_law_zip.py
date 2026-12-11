import sys
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from import_user_law_zip import (
    SOURCES, inspect_document, normalize_text, validate_existing_intake, validate_members, visible_text,
)


class UserLawZipImportTests(unittest.TestCase):
    def test_requires_exactly_the_seven_expected_members(self):
        names = [
            "ФЗ-67-ФЗ-12_06_2002.rtf",
            "З-70-ЗО-10_12_2018.rtf",
            "З-26-ЗО-12_04_2007.rtf",
            "ФКЗ-5-ФКЗ-28_06_2004.rtf",
            "ФЗ-20-ФЗ-10_01_2003.rtf",
            "ФЗ-19-ФЗ-10_01_2003.rtf",
            "З-20-ЗО-07_04_2003.rtf",
        ]
        self.assertEqual(len(validate_members(names)), 7)

    def test_rejects_missing_or_unexpected_members(self):
        with self.assertRaisesRegex(ValueError, "member set mismatch"):
            validate_members(["ФЗ-67-ФЗ-12_06_2002.rtf"])
        with self.assertRaisesRegex(ValueError, "member set mismatch"):
            validate_members([
                "ФЗ-67-ФЗ-12_06_2002.rtf",
                "unexpected.rtf",
            ])

    def test_rejects_duplicate_members(self):
        with self.assertRaisesRegex(ValueError, "duplicate"):
            validate_members(["ФЗ-67-ФЗ-12_06_2002.rtf"] * 2)

    def test_visible_text_normalizes_wrapped_lines_and_html_entities(self):
        rendered = visible_text(
            '<h3>О местном<br>референдуме&nbsp;в Тверской области</h3>'
            '<p>Закон о системе &quot;Выборы&quot;</p>'
        )
        self.assertIn("О местном референдуме в Тверской области", rendered)
        self.assertIn(normalize_text('Закон о системе «Выборы»'), rendered)

    def test_preserves_existing_http_provenance_only_for_matching_bytes(self):
        valid = {
            "records": [
                {
                    "act_id": "fz-67-2002",
                    "original_file_sha256": "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba",
                    "retrieval_transport": "http",
                },
                {
                    "act_id": "tver-code-20-zo-2003",
                    "original_file_sha256": "0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747",
                    "retrieval_transport": "http",
                },
            ]
        }
        validate_existing_intake(valid)
        valid["records"][0]["retrieval_transport"] = "https"
        with self.assertRaisesRegex(ValueError, "transport evidence"):
            validate_existing_intake(valid)

    def test_federal_referendum_law_html_fingerprint_matches_the_received_export(self):
        source = next(item for item in SOURCES if item["act_id"] == "fkz-5-2004-referendum")
        self.assertEqual(
            source["html_sha256"],
            "4fea3176dab0d2e0cef64c5b8e74078e48780b60cd492b929802a9b24c71b59b",
        )

    def test_document_integrity_requires_matching_byte_hash(self):
        source = {
            "act_id": "fixture",
            "source_byte_length": 2,
            "source_sha256": "0" * 64,
        }
        with self.assertRaisesRegex(ValueError, "byte length mismatch"):
            inspect_document(b"x", source)


if __name__ == "__main__":
    unittest.main()
