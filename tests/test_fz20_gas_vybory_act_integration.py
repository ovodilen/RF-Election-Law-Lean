from __future__ import annotations

import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from tools import validate_fz20_gas_vybory_act as act  # noqa: E402


class FZ20GASVyboryActIntegrationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = act.validate_act(ROOT)
        cls.outputs = act.render_outputs(ROOT)

    def test_three_packages_form_the_exact_article_range_one_through_twenty_five(self):
        actual = sorted(self.data["articles"], key=int)
        self.assertEqual(actual, [str(i) for i in range(1, 26)])
        self.assertEqual(len(self.data["packages"]), 3)
        self.assertEqual(
            [package["articles"] for package in self.data["packages"]],
            [
                [str(i) for i in range(1, 11)],
                [str(i) for i in range(11, 21)],
                [str(i) for i in range(21, 26)],
            ],
        )

    def test_act_totals_and_exact_repealed_inventory(self):
        self.assertEqual(
            self.data["actual_totals"],
            {"structural_provisions": 166, "active_provisions": 164, "repealed_provisions": 2},
        )
        repealed = {
            row["provision_id"]
            for _, row, _, _ in self.data["all_rows"]
            if row["status"] == "repealed"
        }
        self.assertEqual(repealed, act.EXPECTED_REPEALED)

    def test_provision_and_rule_identifiers_are_globally_unique(self):
        provisions = [row["provision_id"] for _, row, _, _ in self.data["all_rows"]]
        self.assertEqual(len(provisions), len(set(provisions)))
        rules = [json.loads(line) for line in self.outputs["results/fz20-gas-vybory-act-rules.jsonl"].splitlines()]
        rule_ids = [row["rule_id"] for row in rules]
        self.assertEqual(len(rule_ids), len(set(rule_ids)))
        self.assertEqual(len(rules), 166)

    def test_all_nested_list_items_have_a_parent_in_their_own_article(self):
        for article, row, _, _ in self.data["all_rows"]:
            if row["node_type"] == "list_item":
                parent = next(
                    candidate
                    for candidate in self.data["articles"][article]
                    if candidate["provision_id"] == row["parent_provision_id"]
                )
                self.assertIn(parent["node_type"], {"paragraph", "body"})

    def test_all_three_packages_pin_the_same_untrusted_user_supplied_archive(self):
        source = self.data["source"]
        self.assertEqual(source["sha256"], "6d563687741e91c20e6939e61da8a48bcc4c619348eddc2d22f2c498bec17405")
        self.assertEqual(source["reported_provenance"], "origin_not_embedded_in_upload")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(self.data["edition"]["edition_date_reported"], "2025-05-23")
        self.assertEqual(self.data["edition"]["status"], "secondary_reference_cross_check_only")

    def test_combined_csv_and_jsonl_have_the_same_166_records(self):
        jsonl_rows = [
            json.loads(line)
            for line in self.outputs["results/fz20-gas-vybory-act-rules.jsonl"].splitlines()
        ]
        csv_rows = list(csv.DictReader(self.outputs["results/fz20-gas-vybory-act-rules.csv"].lstrip("\ufeff").splitlines()))
        self.assertEqual(len(jsonl_rows), 166)
        self.assertEqual(len(csv_rows), 166)
        self.assertEqual([row["provision_id"] for row in jsonl_rows], [row["provision_id"] for row in csv_rows])

    def test_combined_exports_are_byte_reproducible(self):
        with tempfile.TemporaryDirectory() as directory:
            temp = Path(directory)
            for _, (_, _, lean_path) in zip(self.data["packages"], act.PACKAGES, strict=True):
                module, _, _ = next(item for item in act.PACKAGES if item[2] == lean_path)
                metadata = json.loads((ROOT / module.META).read_text(encoding="utf-8"))
                for relative in (
                    metadata["source"]["source_path"],
                    metadata["source"]["manifest_path"],
                    module.META,
                    lean_path,
                ):
                    target = temp / relative
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes((ROOT / relative).read_bytes())
            for relative in ("RFElectionLaw.lean", act.ACT_MODULE, act.FACADE_MODULE):
                target = temp / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((ROOT / relative).read_bytes())
            first = act.render_outputs(temp)
            second = act.render_outputs(temp)
            self.assertEqual(first, second)
            for relative, content in first.items():
                target = temp / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(content, encoding="utf-8", newline="")
                self.assertEqual(target.read_bytes().decode("utf-8"), content)

    def test_act_wide_lean_module_and_root_facade_are_canonical(self):
        self.assertEqual((ROOT / act.ACT_MODULE).read_text(encoding="utf-8"), act.render_act_coverage())
        self.assertEqual(
            (ROOT / act.FACADE_MODULE).read_text(encoding="utf-8"),
            "import RFElectionLaw.FZ20GASVybory.ActCoverage\n",
        )
        root = (ROOT / "RFElectionLaw.lean").read_text(encoding="utf-8")
        self.assertEqual(root.count("import RFElectionLaw.FZ20GASVybory\n"), 1)
        self.assertNotIn("import RFElectionLaw.FZ20GASVybory.Articles1_10\n", root)
        self.assertNotIn("import RFElectionLaw.FZ20GASVybory.Articles11_20\n", root)
        self.assertNotIn("import RFElectionLaw.FZ20GASVybory.Articles21_25\n", root)

    def test_act_summary_does_not_promote_official_coverage(self):
        summary = json.loads(self.outputs["results/fz20-gas-vybory-act-summary.json"])
        self.assertEqual(summary["structural_provision_count"], 166)
        self.assertEqual(summary["active_provision_count"], 164)
        self.assertEqual(summary["repealed_provision_count"], 2)
        self.assertEqual(summary["coverage"]["stage"], "locator_recorded")
        self.assertIsNone(summary["coverage"]["official_text_artifact"])
        self.assertIsNone(summary["coverage"]["lean_module"])
        coverage = json.loads((ROOT / "data/coverage.json").read_text(encoding="utf-8"))
        record = next(item for item in coverage["acts"] if item["act_id"] == act.ACT_ID)
        self.assertEqual(record["stage"], "locator_recorded")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIsNone(record["structure_artifact"])
        self.assertIsNone(record["lean_module"])


if __name__ == "__main__":
    unittest.main()
