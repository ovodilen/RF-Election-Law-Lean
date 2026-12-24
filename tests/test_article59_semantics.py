import re
import unittest
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article59SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported(self):
        self.assertIn("import RFElectionLaw.Article59Semantics", self.read("RFElectionLaw.lean"))

    def test_exact_inventory_including_repealed_entries(self):
        structural = self.read("RFElectionLaw/Article59.lean")
        semantics = self.read("RFElectionLaw/Article59Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article59SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))
        self.assertIn('"article-59/paragraph-3.g"', a.group(1))
        self.assertIn('"article-59/paragraph-10"', a.group(1))

    def test_structural_rules_match_current_article_text(self):
        metadata = json.loads(self.read("data/articles52_61_metadata.json"))
        by_id = {x["provision_id"]: x["what"] for x in metadata["articles"]["59"]}
        self.assertIn("заключаются лично кандидатом", by_id["article-59/paragraph-4"])
        self.assertNotIn("заключаются письменно", by_id["article-59/paragraph-4"])
        self.assertIn("находившееся в его пользовании", by_id["article-59/paragraph-6"])
        self.assertIn("размещает на официальном сайте сведения о поступлении и расходовании", by_id["article-59/paragraph-8"])
        self.assertIn("первичные финансовые документы", by_id["article-59/paragraph-9"])
        self.assertNotIn("первичные документы", by_id["article-59/paragraph-8"])

    def test_transition_note_is_attached_to_the_amended_publication_paragraphs(self):
        metadata = json.loads(self.read("data/articles52_61_metadata.json"))
        ids = {x["provision_id"] for x in metadata["transitional_notes"]}
        self.assertNotIn("article-59/paragraph-2", ids)
        self.assertIn("article-59/paragraph-8", ids)
        self.assertIn("article-59/paragraph-9.1", ids)

    def test_semantics_cover_fund_spending_and_reporting(self):
        source = self.read("RFElectionLaw/Article59Semantics.lean")
        for marker in (
            "article59FundControlAssessment",
            "article59FundPurposeAssessment",
            "article59ExpenseCategoryPermitted",
            "article59ContractAndPaymentAssessment",
            "article59ThirdPartySupportAssessment",
            "article59AssociationPropertyExceptionAssessment",
            "article59BankInformationDutyAssessment",
            "article59CommissionPublicationAssessment",
            "article59FinalReportAssessment",
            "article59ReportCopyPublicationAssessment",
            "article59UnusedFundsSettlementAssessment",
            "article59DonorVerificationAssessment",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
