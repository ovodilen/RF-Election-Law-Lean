import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from expand_truncated_quotes import complete_text, migrate


class ExpandTruncatedQuotesTests(unittest.TestCase):
    def test_expands_only_exact_prefixes_and_syncs_jsonl_csv_and_lean(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            results = root / "results"
            results.mkdir()
            lean = root / "Example" / "Module.lean"
            lean.parent.mkdir()
            prefix = "A" * 125
            full = prefix + "\nwith an additional statutory condition."

            records = [
                {
                    "rule_id": "expand-me",
                    "quote": prefix,
                    "formal_rule": {"rule": full},
                    "lean": {"module": "Example.Module", "declarations": ["sampleNorm"]},
                },
                {
                    "rule_id": "keep-excerpt",
                    "quote": "B" * 125,
                    "formal_rule": {"rule": "A paraphrase, not the quoted source text."},
                    "lean": {"module": "Example.Module", "declarations": ["otherNorm"]},
                },
            ]
            jsonl = results / "sample-rules.jsonl"
            jsonl.write_text(
                "".join(json.dumps(row, ensure_ascii=False) + "\n" for row in records),
                encoding="utf-8",
            )
            lean.write_text(
                "def sampleNorm : Norm := {\n  quote := " + json.dumps(prefix) + "\n}\n\n"
                "def otherNorm : Norm := {\n  quote := " + json.dumps("B" * 125) + "\n}\n",
                encoding="utf-8",
            )
            csv_path = results / "sample-rules.csv"
            with csv_path.open("w", encoding="utf-8-sig", newline="") as stream:
                writer = csv.DictWriter(stream, fieldnames=["rule_id", "quote"])
                writer.writeheader()
                writer.writerows([
                    {"rule_id": "expand-me", "quote": prefix},
                    {"rule_id": "keep-excerpt", "quote": "B" * 125},
                ])

            report = migrate(root, write=True)

            updated = [json.loads(line) for line in jsonl.read_text(encoding="utf-8").splitlines()]
            self.assertEqual(updated[0]["quote"], full)
            self.assertEqual(updated[1]["quote"], "B" * 125)
            self.assertEqual(report["safely_expandable_quotes"], 1)
            self.assertEqual(report["unresolved_capped_quotes"], 1)

            lean_text = lean.read_text(encoding="utf-8")
            self.assertIn("quote := " + json.dumps(full), lean_text)
            self.assertIn("quote := " + json.dumps("B" * 125), lean_text)

            with csv_path.open("r", encoding="utf-8-sig", newline="") as stream:
                csv_rows = list(csv.DictReader(stream))
            self.assertEqual(csv_rows[0]["quote"], full)
            self.assertEqual(csv_rows[1]["quote"], "B" * 125)

    def test_expands_exact_quote_prefixes_in_source_metadata(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            data = root / "data"
            data.mkdir()
            quote = "X" * 125
            full = quote + "\nand the remaining statutory text."
            metadata = {
                "articles": {
                    "1": [
                        {"quote": quote, "what": full},
                        {"quote": "Y" * 125, "what": "A paraphrase, not the source text."},
                    ]
                }
            }
            path = data / "sample_metadata.json"
            path.write_text(json.dumps(metadata), encoding="utf-8")

            report = migrate(root, write=True)

            updated = json.loads(path.read_text(encoding="utf-8"))
            rows = updated["articles"]["1"]
            self.assertEqual(rows[0]["quote"], full)
            self.assertEqual(rows[1]["quote"], "Y" * 125)
            self.assertEqual(report["metadata_quotes_expanded"], 1)
            self.assertEqual(report["files_changed"], ["data/sample_metadata.json"])

    def test_duma_quotes_match_the_duma_exporter_normalizer(self):
        value = "7. Requirement:<sup>1</sup>\n\n1) first item;\n\n2) second&nbsp;item."
        expected = "7. Requirement: 1 1) first item; 2) second item."
        self.assertEqual(
            complete_text({"act_id": "fz-20-2014-gd", "what": value}),
            expected,
        )

    def test_non_duma_quotes_preserve_parser_whitespace_and_amendment_notes(self):
        value = "1. First line.\n\nSecond line. (В редакции Федерального закона)"
        self.assertEqual(complete_text({"act_id": "fz-19-2003", "what": value}), value)

    def test_check_mode_does_not_modify_files(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            results = root / "results"
            results.mkdir()
            quote = "Q" * 160
            full = quote + " and a full condition."
            path = results / "sample-rules.jsonl"
            original = json.dumps({
                "rule_id": "one",
                "quote": quote,
                "formal_rule": {"rule": full},
            }) + "\n"
            path.write_text(original, encoding="utf-8")

            report = migrate(root, write=False)

            self.assertEqual(report["safely_expandable_quotes"], 1)
            self.assertEqual(path.read_text(encoding="utf-8"), original)


if __name__ == "__main__":
    unittest.main()
