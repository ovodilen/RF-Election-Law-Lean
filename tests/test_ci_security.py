import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CI = ROOT / ".github" / "workflows" / "ci.yml"
PR_CI = ROOT / ".github" / "workflows" / "pull-request-validation.yml"


class CIPrivilegeTests(unittest.TestCase):
    def test_write_enabled_workflow_does_not_run_on_pull_requests(self):
        source = CI.read_text(encoding="utf-8")
        events = re.search(r"(?ms)^on:\\n(.*?)(?=^permissions:)", source)
        self.assertIsNotNone(events)
        self.assertNotRegex(events.group(1), r"(?m)^  pull_request:")
        self.assertRegex(source, r"(?m)^permissions:\\n  actions: read\\n  contents: read$")
        self.assertEqual(source.count("contents: write"), 1)
        lean_job = re.search(r"(?ms)^  lean:\\n(.*?)(?=^  lean-shards:)", source)
        self.assertIsNotNone(lean_job)
        self.assertRegex(lean_job.group(1), r"(?m)^      contents: write$")

    def test_pull_request_workflow_is_read_only_and_checks_full_build(self):
        source = PR_CI.read_text(encoding="utf-8")
        self.assertRegex(source, r"(?m)^permissions:\\n  contents: read$")
        self.assertNotIn("contents: write", source)
        self.assertNotIn("secrets.GITHUB_TOKEN", source)
        self.assertIn("persist-credentials: false", source)
        self.assertIn('python -m unittest discover -s tests -p "test_*.py" -v', source)
        self.assertIn("python tools/validate_inventory.py", source)
        self.assertIn("python tools/validate_coverage.py", source)
        self.assertIn("python tools/check_lean_module_coverage.py", source)
        self.assertIn("lake build", source)


if __name__ == "__main__":
    unittest.main()
