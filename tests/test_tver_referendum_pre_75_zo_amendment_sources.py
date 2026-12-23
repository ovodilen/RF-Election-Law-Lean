from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OPERATIONS_PATH = ROOT / "data/tver_referendum_pre_75_zo_amendment_operations.json"
AUDIT_PATH = ROOT / "data/tver_referendum_pre_75_zo_amendment_application_audit.json"
APPLICATION_LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/PriorAmendmentApplicationAudit.lean"
ARTICLE_METADATA_PATHS = [
    ROOT / "data/tver_referendum_articles1_10_metadata.json",
    ROOT / "data/tver_referendum_articles11_20_metadata.json",
    ROOT / "data/tver_referendum_articles21_30_metadata.json",
    ROOT / "data/tver_referendum_articles31_40_metadata.json",
    ROOT / "data/tver_referendum_articles41_50_metadata.json",
]
OPERATIONS_PATH = ROOT / "data/tver_referendum_pre_75_zo_amendment_operations.json"
SOURCES_PATH = ROOT / "data/tver_referendum_pre_75_zo_amendment_sources.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"
OPERATIONS_LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/PriorAmendmentOperations.lean"
EVIDENCE_LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/PriorAmendmentEvidence.lean"
EXPECTED = [
    ("6900202207130015", 11, ["3", "14¹", "17", "22", "29", "35", "42", "44", "46", "47", "48"], 5),
    ("6900202312260001", 10, ["8", "14¹", "17", "22", "35", "37", "40", "41", "44", "46"], 3),
]


class TverReferendumPriorAmendmentEvidenceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.operations = json.loads(OPERATIONS_PATH.read_text(encoding="utf-8"))
        cls.sources = json.loads(SOURCES_PATH.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        cls.lean = OPERATIONS_LEAN_PATH.read_text(encoding="utf-8")
        cls.evidence_lean = EVIDENCE_LEAN_PATH.read_text(encoding="utf-8")
        cls.application_audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.operations = json.loads(OPERATIONS_PATH.read_text(encoding="utf-8"))
        cls.application_lean = APPLICATION_LEAN_PATH.read_text(encoding="utf-8")
        cls.article_provisions = {}
        for path in ARTICLE_METADATA_PATHS:
            package = json.loads(path.read_text(encoding="utf-8"))
            for article in package["articles"]:
                cls.article_provisions[article["article_label"]] = {
                    provision["provision_id"]: provision for provision in article["provisions"]
                }

    def test_all_21_numbered_instructions_are_present_and_ordered(self):
        rows = self.operations["amendments"]
        self.assertEqual(len(rows), 2)
        for row, expected in zip(rows, EXPECTED, strict=True):
            pub, count, articles, pages = expected
            self.assertEqual(row["official_publication_number"], pub)
            self.assertEqual(row["operation_count"], count)
            operations = row["operations"]
            self.assertEqual([x["item"] for x in operations], list(range(1, count + 1)))
            self.assertEqual([x["target_article"] for x in operations], articles)
            self.assertTrue(all(x["verbatim_instruction"].startswith(f"{i})") for i, x in enumerate(operations, 1)))
            self.assertTrue(all(x["verbatim_instruction"].strip() for x in operations))
            self.assertTrue(all(1 <= p <= pages for x in operations for p in x["source_pages"]))

    def test_json_verbatim_text_is_identical_to_lean_strings(self):
        for row in self.operations["amendments"]:
            for operation in row["operations"]:
                self.assertIn(json.dumps(operation["verbatim_instruction"], ensure_ascii=False), self.lean)

    def test_source_hashes_and_user_scan_provenance_are_recorded(self):
        for row in self.operations["amendments"]:
            source = row["source"]
            self.assertEqual(len(source["sha256"]), 64)
            self.assertEqual(
                source["source_kind"],
                "official_portal_pdf_download_byte_identical_to_user_supplied_scan",
            )
            self.assertEqual(source["source_provider"], "pravo.gov.ru")
            self.assertEqual(source["source_class"], "official_publication_unverified_transport")
            self.assertFalse(source["source_transport_authenticated"])
            self.assertEqual(source["archive_retrieval_transport"], "http")
            archived = self.sources["evidence_policy"]["source_pdf_binaries_archived_in_repository"]
            self.assertEqual(source["pdf_binary_committed_to_repository"], archived)
            self.assertEqual(len(source["manually_reviewed_pages"]), source["page_count"])

    def test_source_inventory_distinguishes_transcription_from_pdf_archival(self):
        policy = self.sources["evidence_policy"]
        self.assertTrue(policy["amendment_operations_extracted"])
        self.assertTrue(policy["verbatim_amendment_text_transcribed"])
        archived = policy["source_pdf_binaries_archived_in_repository"]
        self.assertTrue(policy["full_primary_amendment_text_archived"])
        self.assertEqual(policy["official_publication_source_provider"], "pravo.gov.ru")
        self.assertEqual(policy["source_class"], "official_publication_unverified_transport")
        self.assertEqual(policy["source_retrieval_transport"], "http")
        self.assertFalse(policy["source_transport_authenticated"])
        self.assertEqual(policy["coverage_stage"], "locator_pending")
        for row in self.sources["amendments"]:
            status = row["exact_text_status"]
            self.assertTrue(status["verbatim_amendment_text_transcribed"])
            self.assertTrue(status["article_level_operations_extracted"])
            self.assertEqual(status["source_pdf_binary_archived_in_repository"], archived)

    def test_lean_evidence_registry_records_transcription_and_archive_state(self):
        self.assertIn("priorAmendmentOperationTextTranscribed_true", self.evidence_lean)
        archived = self.sources["evidence_policy"]["source_pdf_binaries_archived_in_repository"]
        if archived:
            self.assertIn("priorAmendmentSourcePdfsArchived_true", self.evidence_lean)
            self.assertNotIn("priorAmendmentSourcePdfsUnarchived_true", self.evidence_lean)
        else:
            self.assertIn("priorAmendmentSourcePdfsUnarchived_true", self.evidence_lean)
        self.assertEqual(self.evidence_lean.count("verbatimOperationTextTranscribed := true"), 2)
        self.assertIn('priorAmendment2022SourceProvider : String := "pravo.gov.ru"', self.lean)
        self.assertIn('priorAmendment2023SourceProvider : String := "pravo.gov.ru"', self.lean)
        self.assertIn('priorAmendment2022SourceClass : String := "official_publication_unverified_transport"', self.lean)
        self.assertIn('priorAmendment2023SourceClass : String := "official_publication_unverified_transport"', self.lean)
        self.assertIn("priorAmendmentTransportNotAuthenticated", self.lean)
        self.assertIn(
            'priorAmendment2022OfficialPublicationUrl : String := "https://publication.pravo.gov.ru/Document/View/6900202207130015"',
            self.lean,
        )
        self.assertIn(
            'priorAmendment2023OfficialPublicationUrl : String := "https://publication.pravo.gov.ru/Document/View/6900202312260001"',
            self.lean,
        )
        self.assertIn("priorAmendmentOfficialPublicationUrls_exact", self.lean)
        self.assertIn("priorAmendmentEvidenceOfficialPublicationUrls_exact", self.evidence_lean)
        self.assertIn("priorAmendmentTransportCaveat_exact", self.evidence_lean)

    def test_2026_amendment_article_impact_notes_are_not_false_negatives(self):
        expected = {
            "RFElectionLaw/TverReferendum/Articles21_30.lean": "identifies Articles 22 and 24–30 as affected",
            "RFElectionLaw/TverReferendum/Articles31_40.lean": "identifies Articles 31, 32, 34, 35 and 37–40 as affected",
            "RFElectionLaw/TverReferendum/Articles41_50.lean": "identifies Articles 41, 42, 42.1, 44–47 and 50 as affected",
        }
        for relative, phrase in expected.items():
            content = (ROOT / relative).read_text(encoding="utf-8")
            self.assertIn(phrase, content)
            self.assertNotIn("secondary transcription lists no Articles", content)

    def test_parent_law_is_not_misrepresented_as_current_consolidated_text(self):
        self.assertEqual(self.chain["coverage_policy"]["current_stage"], "locator_pending")
        self.assertNotEqual(self.chain["act"]["current_consolidated_text_capture_status"], "archived")
        self.assertEqual(self.chain["scope_history"]["prior_amendment_operation_count"], 21)
        archive_gap = any(
            gap.startswith("Archive the original user-supplied PDF binaries")
            for gap in self.chain["open_evidence_gaps"]
        )
        archived = self.sources["evidence_policy"]["source_pdf_binaries_archived_in_repository"]
        self.assertEqual(archive_gap, not archived)
        self.assertEqual(self.chain["scope_history"]["act_snapshot_contains_amendment_notes_through"], "2023-12-25")
        self.assertEqual(len(self.chain["scope_history"]["prior_amendment_layers_identified_in_75_zo_preamble"]), 2)
        reconciliation = self.chain["scope_history"]["law_83_zo_item_1_mhtml_placement_reconciliation"]
        self.assertEqual(reconciliation["mhtml_observed_article"], "7")
        self.assertEqual(reconciliation["legal_target_article"], "8")
        self.assertEqual(reconciliation["source_pdf_page"], 1)


    def test_application_audit_has_all_21_operations_and_lean_statuses(self):
        source = {a["official_publication_number"]: a["operations"] for a in self.operations["amendments"]}
        self.assertEqual(self.application_audit["counts"], {
            "total_operations": 21, "reflected_in_snapshot": 18,
            "superseded_by_later_amendment": 1, "partially_reconciled_source_conflict": 2,
        })
        lean_status = {
            "reflected_in_snapshot": "reflectedInSnapshot",
            "superseded_by_later_amendment": "supersededByLaterAmendment",
            "partially_reconciled_source_conflict": "partiallyReconciledSourceConflict",
        }
        total = 0
        for amendment in self.application_audit["amendments"]:
            source_rows = source[amendment["publication_number"]]
            self.assertEqual(len(source_rows), len(amendment["operations"]))
            for audited, original in zip(amendment["operations"], source_rows, strict=True):
                self.assertEqual((audited["item"], audited["target_article"], audited["source_pages"]),
                                 (original["item"], original["target_article"], original["source_pages"]))
                row = f'{{ publicationNumber := "{amendment["publication_number"]}", item := {audited["item"]}, targetArticle := "{audited["target_article"]}", sourcePages := [{", ".join(map(str, audited["source_pages"]))}], status := .{lean_status[audited["status"]]} }}'
                self.assertIn(row, self.application_lean)
                total += 1
        self.assertEqual(total, 21)
        self.assertIn("в части 17 слова «членах участковой комиссии референдума с правом совещательного голоса» исключить;", self.lean)

    def test_application_evidence_matches_article_package_text(self):
        for amendment in self.application_audit["amendments"]:
            for operation in amendment["operations"]:
                for evidence in operation["evidence"]:
                    article = evidence["article"]
                    provision_id = evidence["provision_id"]
                    self.assertIn(article, self.article_provisions)
                    self.assertIn(provision_id, self.article_provisions[article])
                    provision = self.article_provisions[article][provision_id]
                    for phrase in evidence.get("contains", []):
                        self.assertIn(phrase, provision["text"], f'{amendment["publication_number"]} item {operation["item"]}')
                    for phrase in evidence.get("not_contains", []):
                        self.assertNotIn(phrase, provision["text"], f'{amendment["publication_number"]} item {operation["item"]}')
                    for phrase in evidence.get("source_contains", []):
                        self.assertIn(phrase, provision.get("source_text", ""))
                    for phrase in evidence.get("source_not_contains", []):
                        self.assertNotIn(phrase, provision.get("source_text", ""))

    def test_article44_part17_source_conflict_matches_scanned_deletion(self):
        text = self.article_provisions["44"]["article-44/paragraph-17"]["text"]
        phrase = "членах участковой комиссии референдума с правом совещательного голоса"
        self.assertIn("сведения о, проводивших голосование вне помещения для голосования", text)
        self.assertIn(phrase, text)

        amendment = next(
            row for row in self.operations["amendments"]
            if row["official_publication_number"] == "6900202207130015"
        )
        instruction = next(row for row in amendment["operations"] if row["item"] == 8)["verbatim_instruction"]
        self.assertIn(
            "а) в части 6 слова «членам участковой комиссии референдума с правом совещательного голоса» исключить;",
            instruction,
        )
        self.assertIn(
            "в) в части 17 слова «членах участковой комиссии референдума с правом совещательного голоса» исключить;",
            instruction,
        )
        conflict = self.chain["scope_history"]["law_26_zo_article_44_item_8c_mhtml_conflict"]
        self.assertEqual(conflict["instruction_target_phrase"], phrase)
        self.assertTrue(conflict["mhtml_contains_instruction_target"])
        self.assertEqual(conflict["conflict_kind"], "deletion_instruction_not_reflected_in_mhtml_snapshot")
        self.assertIn("членах участковой комиссии референдума с правом совещательного голоса", conflict["exact_instruction"])

    def test_article48_partial_reconciliation_is_preserved(self):
        provision = self.article_provisions["48"]["article-48/paragraph-5"]
        phrase = "со дня опубликования официальных результатов референдума"
        self.assertEqual(provision["text"].count(phrase), 1)
        self.assertEqual(provision["source_text"].count(phrase), 2)

        conflict = self.chain["scope_history"]["law_26_zo_article_48_item_11_mhtml_reconciliation"]
        second = conflict["second_replacement"]
        self.assertFalse(second["old_text_found_in_mhtml_source_text"])
        self.assertFalse(second["new_text_found_in_mhtml_source_text"])
        self.assertFalse(second["old_text_found_in_structured_text"])
        self.assertFalse(second["new_text_found_in_structured_text"])
        self.assertEqual(second["disposition"], "unresolved_not_reconstructed")
        self.assertNotIn(second["old_text"], provision["source_text"])
        self.assertNotIn(second["new_text"], provision["source_text"])


    def test_archived_amendment_pdfs_match_the_recorded_scans_and_manifests(self):
        if not self.sources["evidence_policy"]["source_pdf_binaries_archived_in_repository"]:
            self.skipTest("PDF archive is created by the source-archive workflow")
        import hashlib
        expected = {
            "6900202207130015": ("sources/tver/2022-26-ZO.pdf", "sources/tver/2022-26-ZO.manifest.json"),
            "6900202312260001": ("sources/tver/2023-83-ZO.pdf", "sources/tver/2023-83-ZO.manifest.json"),
        }
        for amendment in self.sources["amendments"]:
            publication = amendment["official_publication_number"]
            pdf_path, manifest_path = expected[publication]
            status = amendment["exact_text_status"]
            source = amendment["verbatim_source"]
            archived_pdf = ROOT / pdf_path
            self.assertEqual(status["source_pdf_archive_path"], pdf_path)
            self.assertEqual(status["source_pdf_manifest_path"], manifest_path)
            self.assertEqual(source["archive_path"], pdf_path)
            self.assertTrue(archived_pdf.is_file())
            raw = archived_pdf.read_bytes()
            digest = hashlib.sha256(raw).hexdigest()
            self.assertEqual(len(raw), status["source_pdf_byte_length"])
            self.assertEqual(digest, status["source_pdf_sha256"])
            manifest = json.loads((ROOT / manifest_path).read_text(encoding="utf-8"))
            self.assertEqual(manifest["archive_path"], pdf_path)
            self.assertEqual(manifest["official_publication_number"], publication)
            self.assertEqual(manifest["byte_length"], len(raw))
            self.assertEqual(manifest["sha256"], digest)
            self.assertEqual(manifest["retrieval_transport"], "http")
            self.assertEqual(manifest["transport_security"], "unencrypted_http")
            self.assertEqual(manifest["server_authentication"], "not_authenticated_by_tls")
            self.assertTrue(manifest["user_supplied_copy"]["byte_identical"])
            self.assertIn("does not authenticate the server by TLS", manifest["provenance_note"])
        chain_sources = self.chain["source_artifacts"]["prior_amendment_user_supplied_pdfs"]
        self.assertTrue(chain_sources["law_26_zo_2022"]["pdf_binary_committed_to_repository"])
        self.assertTrue(chain_sources["law_83_zo_2023"]["pdf_binary_committed_to_repository"])


    def test_evidence_document_matches_the_committed_pdf_archive(self):
        evidence = (ROOT / "docs/TVER_REFERENDUM_2022_2023_AMENDMENT_EVIDENCE.md").read_text(encoding="utf-8")
        expected_sources = [
            "sources/tver/2022-26-ZO.pdf",
            "sources/tver/2022-26-ZO.manifest.json",
            "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0",
            "sources/tver/2023-83-ZO.pdf",
            "sources/tver/2023-83-ZO.manifest.json",
            "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3",
        ]
        for source in expected_sources:
            self.assertIn(source, evidence)
        self.assertIn("Бинарные файлы были переданы по HTTP, поэтому сервер не аутентифицирован TLS", evidence)
        self.assertIn("publication.pravo.gov.ru", evidence)
        self.assertIn("official_publication_unverified_transport", evidence)
        self.assertIn("transport_authenticated=false", evidence)
        self.assertIn("совпадают с предоставленными пользователем копиями побайтно", evidence)
        self.assertNotIn("PDF-бинарники пока не включены в Git", evidence)
        self.assertNotIn("оригинальные PDF не включены в Git", evidence)


if __name__ == "__main__":
    unittest.main()
