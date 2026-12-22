from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_lean_shard import plan_shards


class LeanBuildShardTests(unittest.TestCase):
    def make_tree(self, root: Path) -> None:
        files = {
            "RFElectionLaw/Core.lean": 10,
            "RFElectionLaw/Rules.lean": 9,
            "RFElectionLaw/Nested/A.lean": 6,
            "RFElectionLaw/Nested/B.lean": 4,
            "RFElectionLaw/Duma.lean": 1,
            "RFElectionLaw/PresidentialElection.lean": 1,
        }
        for relative, size in files.items():
            path = root / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("-- " + ("x" * max(0, size - 5)) + "\n", encoding="utf-8")

    def test_each_leaf_module_is_assigned_once_and_aggregators_are_excluded(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            self.make_tree(root)
            shards = plan_shards(root, 2)
            modules = [module for shard in shards for module in shard]
            self.assertCountEqual(
                modules,
                [
                    "RFElectionLaw.Core",
                    "RFElectionLaw.Rules",
                    "RFElectionLaw.Nested.A",
                    "RFElectionLaw.Nested.B",
                ],
            )
            self.assertEqual(len(modules), len(set(modules)))

    def test_shards_are_balanced_by_source_size(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            self.make_tree(root)
            shards = plan_shards(root, 2)
            loads = [
                sum((root / (module.replace(".", "/") + ".lean")).stat().st_size for module in shard)
                for shard in shards
            ]
            self.assertLessEqual(max(loads) - min(loads), 2)

    def test_plan_is_deterministic(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            self.make_tree(root)
            self.assertEqual(plan_shards(root, 3), plan_shards(root, 3))

    def test_rejects_nonpositive_shard_count(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            self.make_tree(root)
            with self.assertRaises(ValueError):
                plan_shards(root, 0)


if __name__ == "__main__":
    unittest.main()
