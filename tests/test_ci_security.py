import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CI = ROOT / ".github" / "workflows" / "ci.yml"
PR_CI = ROOT / ".github" / "workflows" / "pull-request-validation.yml"


class CIPrivilegeTests(unittest.TestCase):
    def test_write_enabled_workflow_does_not_run_on_pull_requests(self):
        source = CI.read_text(encoding="utf-8")
        header = source.split("concurrency:", 1)[0]
        self.assertIn("  push:", header)
        self.assertNotIn("  pull_request:", header)
        self.assertIn("if: github.ref == 'refs/heads/main'", source)
        self.assertIn("  contents: read", header)
        self.assertEqual(source.count("contents: write"), 1)

        lean_job = source.split("\n  lean:\n", 1)[1].split("\n  lean-shards:\n", 1)[0]
        self.assertIn("      contents: write", lean_job)
        self.assertNotIn("GITHUB_TOKEN", lean_job)

        inventory_job = source.split("\n  inventory:\n", 1)[1]
        self.assertIn("GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}", inventory_job)
        self.assertIn("python tools/validate_coverage.py", inventory_job)

    def test_pull_request_workflow_is_read_only_and_checks_full_build(self):
        source = PR_CI.read_text(encoding="utf-8")
        header = source.split("concurrency:", 1)[0]
        self.assertIn("  pull_request:", header)
        self.assertIn("  actions: read", header)
        self.assertIn("  contents: read", header)
        self.assertNotIn("contents: write", source)
        self.assertIn("GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}", source)
        self.assertIn("persist-credentials: false", source)
        self.assertIn('python -m unittest discover -s tests -p "test_*.py" -v', source)
        self.assertIn("python tools/validate_inventory.py", source)
        self.assertIn("python tools/validate_coverage.py", source)
        self.assertIn("python tools/check_lean_module_coverage.py", source)
        self.assertIn("shard: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]", source)
        self.assertIn("python tools/build_lean_shard.py --shards 16 --shard", source)
        self.assertIn("needs: [validate, lean-shards]", source)
        self.assertIn("lake build RFElectionLaw", source)


if __name__ == "__main__":
    unittest.main()
