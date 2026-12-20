"""Shared, source-qualified impact metadata for Tver Referendum Law No. 75-ZO."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MATRIX_PATH = ROOT / "data/tver_referendum_75_zo_amendment_impact.json"
MATRIX = json.loads(MATRIX_PATH.read_text(encoding="utf-8"))

ARTICLE_NUMBERS = MATRIX["scope"]["distinct_article_numbers"]
ARTICLE_LABELS = MATRIX["scope"]["article_labels"]


def make_amendment_context(
    package_article_labels: list[str],
    *,
    package_articles: list[str] | None = None,
    package_appendices: list[int] | None = None,
) -> dict:
    package_labels = list(package_article_labels)
    context = {
        "latest_amendment": MATRIX["citation"],
        "publication_number": MATRIX["official_publication_number"],
        "official_publication_url": MATRIX["official_publication_url"],
        "publication_date": MATRIX["published_on"],
        "archive_path": MATRIX["archived_pdf"]["path"],
        "artifact_sha256": MATRIX["archived_pdf"]["sha256"],
        "artifact_byte_length": MATRIX["archived_pdf"]["byte_length"],
        "transport_security": "unencrypted_http",
        "server_authentication": "not_authenticated_by_tls",
        "amended_articles_visible_in_secondary_transcription": ARTICLE_NUMBERS,
        "amended_article_labels_visible_in_secondary_transcription": ARTICLE_LABELS,
        "changed_articles_in_secondary_transcription": ARTICLE_NUMBERS,
        "articles_11_13_affected_in_secondary_transcription": [11, 12, 13],
        "this_package_amended_article_labels_visible_in_secondary_transcription": package_labels,
        "this_package_articles_listed_as_affected": package_labels,
        "this_package_affected_by_amendment": bool(package_labels),
        "package_impact_note": (
            "The corrected secondary OCR impact map lists these article labels in this package: "
            + ", ".join(package_labels)
            + ". The map is for navigation only; exact amendment operations require page-image verification."
        ),
        "transition_reference_articles": [37],
        "transition_reference_parts": ["10", "11"],
        "delayed_application": (
            "Parts 10 and 11 of Article 37, concerning remote opening of special referendum-fund accounts, "
            "apply to legal relations connected with referendums appointed after 01.01.2028."
        ),
        "transcription_source": MATRIX["transcription"]["url"],
        "transcription_evidence_class": MATRIX["transcription"]["evidence_class"],
        "transcription_provenance": (
            "Secondary OCR transcription is used for impact navigation only, not as the verbatim source for Lean quotations."
        ),
        "operation_ledger_path": MATRIX["project_status"]["operation_ledger_path"],
        "primary_pdf_visual_review": MATRIX["primary_pdf_visual_review"],
        "effective_date": MATRIX["effective_date"]["effective_on"],
        "reconciliation_status": (
            "The 43 amendment operations are recorded in a separate Lean ledger after page-image review. "
            "They are not applied to historical base-law quotations; byte identity of the viewed copy to the archived PDF is not verified."
        ),
        "provenance": (
            "The official publication PDF is archived, but its retrieval was over HTTP without TLS authentication. "
            "The OCR transcription is secondary and is not used as verbatim legal text."
        ),
        "effective_date_reconciliation": {
            "repository_source_manifest": MATRIX["effective_date"]["official_publication_date"],
            "official_publication_record_date": MATRIX["effective_date"]["official_publication_date"],
            "legislative_assembly_website_displayed_date": MATRIX["effective_date"]["legislative_assembly_page_displayed_effective_date"],
            "clause_as_reported_by_secondary_transcription": MATRIX["effective_date"]["clause_as_reported_by_ocr"],
            "status": MATRIX["effective_date"]["status"],
            "effective_on": MATRIX["effective_date"]["effective_on"],
            "primary_clause": MATRIX["effective_date"]["article_2_part_1"],
        },
    }
    if package_articles is not None:
        context["package_articles"] = list(package_articles)
    if package_appendices is not None:
        context["package_appendices"] = list(package_appendices)
    return context


def make_amendment_summary() -> dict:
    return {
        "amendment_citation": MATRIX["citation"],
        "publication_number": MATRIX["official_publication_number"],
        "publication_date": MATRIX["published_on"],
        "official_publication_url": MATRIX["official_publication_url"],
        "artifact_path": MATRIX["archived_pdf"]["path"],
        "artifact_sha256": MATRIX["archived_pdf"]["sha256"],
        "transport_security": "unencrypted_http",
        "amended_articles_visible_in_secondary_transcription": ARTICLE_NUMBERS,
        "amended_article_labels_visible_in_secondary_transcription": ARTICLE_LABELS,
        "transition_reference_articles": [37],
        "transition_reference_parts": ["10", "11"],
        "effective_date": MATRIX["effective_date"]["effective_on"],
        "operation_ledger_path": MATRIX["project_status"]["operation_ledger_path"],
        "primary_pdf_visual_review": MATRIX["primary_pdf_visual_review"],
        "reconciliation_status": (
            "43 amendment operations are separately represented in Lean after page-image review; they are not applied to historical base-law quotations."
        ),
        "provenance": (
            "Official publication locator and PDF artifact are recorded; retrieval was over HTTP. "
            "Secondary OCR is not used as verbatim Norm source."
        ),
    }
