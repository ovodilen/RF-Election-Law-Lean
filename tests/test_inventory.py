import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INVENTORY = ROOT / "data" / "inventory.json"
VALIDATOR = ROOT / "tools" / "validate_inventory.py"


class InventoryTests(unittest.TestCase):
    def setUp(self):
        self.document = json.loads(INVENTORY.read_text(encoding="utf-8"))

    def test_inventory_is_explicitly_incomplete(self):
        self.assertIs(self.document["inventory_is_complete"], False)

    def test_record_ids_are_unique(self):
        ids = [act["id"] for act in self.document["acts"]]
        self.assertEqual(len(ids), len(set(ids)))

    def test_both_jurisdictions_are_present(self):
        jurisdictions = {act["jurisdiction"] for act in self.document["acts"]}
        self.assertEqual(jurisdictions, {"federal", "tver"})

    def test_validator_accepts_repository_inventory(self):
        result = subprocess.run(
            [sys.executable, str(VALIDATOR)],
            cwd=ROOT,
            check=False,
            capture_output=True,
            text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
