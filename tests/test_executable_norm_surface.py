import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEAN_ROOT = ROOT / "RFElectionLaw"


class ExecutableNormSurfaceTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def coverage_modules(self):
        found = []
        pattern = re.compile(r"(?m)^def\s+[A-Za-z0-9_]+\s*:\s*ArticleCoverage\b")
        for path in LEAN_ROOT.rglob("*.lean"):
            if path.name == "Norms.lean":
                continue
            content = path.read_text(encoding="utf-8")
            if pattern.search(content):
                found.append(path)
        return found

    def imported_module_closure(self):
        modules = {}
        for path in LEAN_ROOT.rglob("*.lean"):
            module = ".".join(path.relative_to(ROOT).with_suffix("").parts)
            modules[module] = path
        root_module = "RFElectionLaw"
        root_path = ROOT / "RFElectionLaw.lean"
        visited = set()
        pending = [root_path]
        import_pattern = re.compile(r"(?m)^import\s+([A-Za-z0-9_.]+)\s*$")
        while pending:
            path = pending.pop()
            module = root_module if path == root_path else ".".join(
                path.relative_to(ROOT).with_suffix("").parts
            )
            if module in visited:
                continue
            visited.add(module)
            source = path.read_text(encoding="utf-8")
            for imported in import_pattern.findall(source):
                target = modules.get(imported)
                if target is not None and imported not in visited:
                    pending.append(target)
        return visited

    def test_generic_interpreter_is_part_of_root_build(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Semantics.Norms", root)
        self.assertIn("import RFElectionLaw.Semantics.NormsExamples", root)

    def test_existing_article_coverage_modules_are_all_reachable_from_root(self):
        modules = self.coverage_modules()
        self.assertGreater(len(modules), 50)
        reachable = self.imported_module_closure()
        missing = []
        for path in modules:
            module = ".".join(path.relative_to(ROOT).with_suffix("").parts)
            if module not in reachable:
                missing.append(module)
        self.assertEqual(
            missing, [],
            f"ArticleCoverage modules missing from root import closure: {missing}",
        )

    def test_semantic_force_mapping_covers_all_annotated_norm_kinds(self):
        source = self.read("RFElectionLaw/Semantics/Norms.lean")
        for kind in (
            "duty", "prohibition", "permission", "power", "right",
            "procedure", "exception", "responsibility", "effect", "delegation",
        ):
            with self.subTest(kind=kind):
                self.assertIn(f"| .{kind} => some .{kind}", source)
        self.assertIn("| .other => none", source)

    def test_unknown_evidence_is_never_defaulted_to_true(self):
        source = self.read("RFElectionLaw/Semantics/Norms.lean")
        for field in (
            "editionResolved", "scopeEstablished",
            "conditionsSatisfied", "exceptionsAbsent",
        ):
            self.assertRegex(source, rf"{field}\s*:\s*Option Bool")
        unknown = source.split("def NormEvidence.unknown", 1)[1].split("/--", 1)[0]
        self.assertEqual(unknown.count(":= none"), 4)

    def test_no_placeholder_proofs_in_the_new_semantic_layer(self):
        for relative in (
            "RFElectionLaw/Semantics/Norms.lean",
            "RFElectionLaw/Semantics/NormsExamples.lean",
        ):
            source = self.read(relative)
            self.assertNotIn("sorry", source)
            self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
