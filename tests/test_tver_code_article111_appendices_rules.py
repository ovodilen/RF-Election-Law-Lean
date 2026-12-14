from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
import unittest
from email import policy
from email.parser import BytesParser
from html import unescape
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_code_article111_appendices_metadata.json"
SOURCE_SHA = "0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747"


def extract_blocks(raw: bytes) -> list[str]:
    message = BytesParser(policy=policy.default).parsebytes(raw)
    part = next(p for p in message.walk() if p.get_content_type() == "text/html")
    payload = part.get_payload(decode=True)
    document = payload.decode(part.get_content_charset() or "windows-1251")
    output = []
    for match in re.finditer(r"<(p|h[1-6]|pre)\b[^>]*>(.*?)</\1\s*>", document, re.I | re.S):
        text = re.sub(r"<[^>]*>", " ", match.group(2))
        output.append(re.sub(r"\s+", " ", unescape(text)).strip())
    return output


class TverCodeArticle111AppendicesTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_code_article111_appendices_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.raw = (ROOT / cls.data["source"]["path"]).read_bytes()
        cls.blocks = extract_blocks(cls.raw)

    def test_source_hash_transport_and_html_part_are_pinned(self):
        source = self.data["source"]
        self.assertEqual(len(self.raw), 1_316_092)
        self.assertEqual(hashlib.sha256(self.raw).hexdigest(), SOURCE_SHA)
        self.assertEqual(source["source_sha256"], SOURCE_SHA)
        message = BytesParser(policy=policy.default).parsebytes(self.raw)
        part = next(p for p in message.walk() if p.get_content_type() == "text/html")
        payload = part.get_payload(decode=True)
        self.assertEqual(len(payload), 1_303_598)
        self.assertEqual(hashlib.sha256(payload).hexdigest(), source["html_payload_sha256"])
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertEqual(source["coverage_effect"], "none; coverage remains locator_recorded")

    def test_article_111_is_the_final_article_and_is_repealed(self):
        article = self.data["article"]
        self.assertEqual(article["article_label"], "111")
        self.assertEqual(article["status"], "repealed")
        self.assertEqual(self.blocks[article["source_block_index"]], article["source_heading"])
        self.assertIn("06.10.2011", article["status_text"])
        for label in self.data["scope"]["absent_article_labels"]:
            self.assertFalse(any(re.match(rf"^Статья\s*{label}\b", block) for block in self.blocks if block))

    def test_no_fictitious_articles_are_created(self):
        self.assertEqual(self.data["scope"]["actual_article_labels"], ["111"])
        self.assertTrue(self.data["scope"]["no_fictitious_articles"])
        self.assertEqual(self.data["scope"]["appendix_numbers"], list(range(1, 10)))

    def test_all_appendix_statuses_are_preserved(self):
        appendices = {item["appendix_number"]: item for item in self.data["appendices"]}
        self.assertEqual(len(appendices), 9)
        for number in [1, 2, 3, 7, 8]:
            self.assertEqual(appendices[number]["status"], "repealed")
        for number in [4, 5, 6]:
            self.assertEqual(appendices[number]["status"], "excluded")
        self.assertEqual(appendices[9]["status"], "active")

    def test_appendix_9_is_a_form_not_a_fabricated_norm_list(self):
        appendix = self.data["appendices"][-1]
        self.assertEqual(appendix["appendix_number"], 9)
        self.assertEqual(len(appendix["form_fields"]), 14)
        ids = [field["field_id"] for field in appendix["form_fields"]]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertIn("notarial_endorsement", ids)
        self.assertIn("candidate_conviction_note", ids)
        self.assertIn("optional_omission_footnote", ids)
        self.assertEqual(
            [block["source_block_index"] for block in appendix["source_blocks"] if block["kind"] == "table_column"],
            [2471, 2472, 2473, 2474],
        )

    def test_each_package_source_block_has_exactly_one_owner_and_matches_archive(self):
        expected = {self.data["article"]["source_block_index"]: self.data["article"]["source_heading"]}
        expected.update({item["source_block_index"]: item["text"] for item in self.data["closing_metadata"]})
        for appendix in self.data["appendices"]:
            for item in appendix["source_blocks"]:
                expected[item["source_block_index"]] = item["text"]
        self.assertEqual(len(expected), 86)
        for index, text in expected.items():
            self.assertEqual(self.blocks[index], text, f"source block {index}")
        expected_nonempty = {index for index in range(2349, 2487) if self.blocks[index]}
        self.assertEqual(set(expected), expected_nonempty)

    def test_closing_metadata_is_not_mixed_into_legal_provisions(self):
        self.assertEqual(len(self.data["closing_metadata"]), 4)
        self.assertEqual(
            [item["kind"] for item in self.data["closing_metadata"]],
            ["signatory", "city", "enactment_date", "law_number"],
        )

    def test_amendment_evidence_is_separate_from_consolidated_source_bytes(self):
        citations = {item["citation"] for item in self.data["official_amendment_references"]}
        self.assertIn("Закон Тверской области от 06.10.2011 № 58-ЗО", citations)
        self.assertIn("Закон Тверской области от 05.07.2012 № 51-ЗО", citations)
        self.assertIn("Закон Тверской области от 01.07.2025 № 39-ЗО", citations)
        self.assertTrue(all(not item["official_binary_archived"] for item in self.data["official_amendment_references"]))

    def test_export_is_deterministic_and_all_outputs_exist(self):
        subprocess.run(
            [sys.executable, "tools/export_tver_code_article111_appendices_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        for path in [
            ROOT / "RFElectionLaw/TverElectionCode/Article111_Appendices.lean",
            ROOT / "results/tver-code-article111-appendices-rules.jsonl",
            ROOT / "results/tver-code-article111-appendices-rules.csv",
            ROOT / "results/tver-code-article111-appendices-appendices.jsonl",
            ROOT / "results/tver-code-article111-appendices-source-structure.jsonl",
            ROOT / "results/tver-code-article111-appendices-amendment-evidence.jsonl",
            ROOT / "results/tver-code-article111-appendices-summary.json",
        ]:
            self.assertTrue(path.exists(), str(path))
        lean = (ROOT / "RFElectionLaw/TverElectionCode/Article111_Appendices.lean").read_text(encoding="utf-8")
        self.assertIn("tverArticle111Coverage", lean)
        self.assertIn("tverCodeAppendix9FormFields", lean)
        self.assertIn("tverCodeArticle111Appendices_source_block_indices_nodup", lean)


if __name__ == "__main__":
    unittest.main()
