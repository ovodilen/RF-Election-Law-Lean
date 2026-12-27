import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
WORKFLOW = ROOT / ".github" / "workflows" / "ci.yml"


class InventoryQuotePreparationTests(unittest.TestCase):
    def test_inventory_restores_quotes_before_full_exporter_suite(self):
        workflow = WORKFLOW.read_text(encoding="utf-8")
        inventory_marker = "\n  inventory:\n"
        self.assertIn(inventory_marker, workflow)
        inventory = workflow.split(inventory_marker, 1)[1]

        restore_step = inventory.index(
            "Restore source-metadata quotations before inventory tests"
        )
        full_suite = inventory.index(
            'python -m unittest discover -s tests -p "test_*.py" -v'
        )
        self.assertLess(restore_step, full_suite)
        preparation = inventory[restore_step:full_suite]
        self.assertIn("tests.test_expand_truncated_quotes", preparation)
        self.assertIn("tools/expand_truncated_quotes.py --write", preparation)
        self.assertIn("tools/expand_truncated_quotes.py --check", preparation)


if __name__ == "__main__":
    unittest.main()
