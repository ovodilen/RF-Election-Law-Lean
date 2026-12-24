import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article57SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported(self):
        self.assertIn("import RFElectionLaw.Article57Semantics", self.read("RFElectionLaw.lean"))

    def test_exact_inventory_including_repealed_paragraphs(self):
        structural = self.read("RFElectionLaw/Article57.lean")
        semantics = self.read("RFElectionLaw/Article57Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article57SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))
        self.assertIn('"article-57/paragraph-4"', a.group(1))
        self.assertIn('"article-57/paragraph-5"', a.group(1))

    def test_clause_semantics_cover_budget_and_account_rules(self):
        source = self.read("RFElectionLaw/Article57Semantics.lean")
        for marker in (
            "article57ElectionFinancingAssessment",
            "article57SpecialCommissionFinancingAssessment",
            "article57ReferendumFinancingAssessment",
            "article57PrincipalAdministratorMatches",
            "article57FinancialReportingAssessment",
            "article57AccountProcedureAssessment",
            "article57AccountBankAllowed",
            "article57BankTransactionReportingAssessment",
            "article57BankChargesAssessment",
            "article57SeparateBudgetAccountingAssessment",
            "article57ProcurementAssessment",
            "article57PreAppointmentProcurementAssessment",
            "article57YearEndCarryoverAssessment",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
