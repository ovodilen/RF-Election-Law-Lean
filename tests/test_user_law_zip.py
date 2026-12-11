import sys
import unittest

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from import_user_law_zip import inspect_document, normalize_text, validate_members, visible_text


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

    def test_document_integrity_requires_matching_byte_hash(self):
        source = {
            "act_id": "fixture",
            "source_byte_length": 1,
            "source_sha256": "0" * 64,
        }
        with self.assertRaisesRegex(ValueError, "byte length mismatch"):
            inspect_document(b"x", source)


if __name__ == "__main__":
    unittest.main()
