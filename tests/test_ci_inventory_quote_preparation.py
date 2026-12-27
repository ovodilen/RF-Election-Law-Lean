import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
WORKFLOW = ROOT / ".github" / "workflows" / "ci.yml"

REQUIRED_EXPORTS = (
    "export_articles1_10_1_rules.py",
    "export_article12_rules.py",
    "export_fkz5_articles1_10_rules.py",
    "export_duma_articles1_10_rules.py",
    "export_duma_articles11_20_rules.py",
    "export_duma_articles21_30_rules.py",
    "export_duma_articles31_40_rules.py",
    "export_duma_articles41_50_rules.py",
    "export_duma_articles51_60_rules.py",
    "export_duma_articles61_70_rules.py",
    "export_duma_articles71_80_rules.py",
    "export_duma_articles81_90_rules.py",
    "export_duma_articles91_100_rules.py",
    "export_duma_articles101_104_rules.py",
    "export_presidential_articles1_10_rules.py",
    "export_presidential_articles11_20_rules.py",
    "export_presidential_articles21_30_rules.py",
    "export_presidential_articles31_40_rules.py",
    "export_presidential_articles41_50_rules.py",
    "export_presidential_articles51_60_rules.py",
    "export_presidential_articles61_70_rules.py",
    "export_presidential_articles71_80_rules.py",
    "export_presidential_articles81_88_rules.py",
)


class InventoryQuotePreparationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.workflow = WORKFLOW.read_text(encoding="utf-8")
        cls.lean = cls.workflow.split("\n  lean:\n", 1)[1].split(
            "\n  inventory:\n", 1
        )[0]
        inventory = cls.workflow.split("\n  inventory:\n", 1)[1]
        cls.inventory_header, cls.inventory_steps = inventory.split(
            "    steps:\n", 1
        )

    def test_inventory_waits_for_generated_exports_on_main_ref(self):
        self.assertIn("needs: [lean]", self.inventory_header)
        self.assertIn("needs.lean.result == 'success'", self.inventory_header)
        self.assertIn("needs.lean.result == 'skipped'", self.inventory_header)
        self.assertIn("ref: ${{ github.ref }}", self.inventory_steps)

    def test_source_preparation_regenerates_every_quote_affected_export(self):
        for exporter in REQUIRED_EXPORTS:
            self.assertIn(f"python tools/{exporter}", self.lean)
        self.assertIn("git add -u", self.lean)
        self.assertIn(
            "Commit generated legal exports after quotation migration", self.lean
        )

    def test_inventory_only_checks_migration_and_does_not_modify_source_files(self):
        verify = self.inventory_steps.index(
            "Verify source-metadata quotations are current"
        )
        full_suite = self.inventory_steps.index(
            'python -m unittest discover -s tests -p "test_*.py" -v'
        )
        self.assertLess(verify, full_suite)
        preparation = self.inventory_steps[verify:full_suite]
        self.assertIn("tools/expand_truncated_quotes.py --check", preparation)
        self.assertNotIn("--write", preparation)


if __name__ == "__main__":
    unittest.main()
