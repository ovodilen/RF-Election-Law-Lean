#!/usr/bin/env python3
"""Extract a conservative structural outline from a Pravo.gov.ru MHTML export."""
from __future__ import annotations

import argparse
import hashlib
import json
import re
from email import policy
from email.parser import BytesParser
from html.parser import HTMLParser
from pathlib import Path

SUPER_DIGITS = str.maketrans("0123456789", "⁰¹²³⁴⁵⁶⁷⁸⁹")
BLOCK_TAGS = {"p", "h1", "h2", "h3", "h4", "h5", "h6"}
SECTION_RE = re.compile(r"^(ГЛАВА|Глава|РАЗДЕЛ|Раздел|ПОДРАЗДЕЛ|Подраздел)\s+", re.I)
ARTICLE_RE = re.compile(
    r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$",
    re.I,
)
REPEALED_RE = re.compile(
    r"^\s*\(?\s*(?:Статья\s+)?(?:утратила|утратил|утратило)\s+силу\b", re.I
)
EXCLUDED_RE = re.compile(r"^\s*\(?\s*исключен[ао]?\b", re.I)


class BlockTextParser(HTMLParser):
    """Collect block text and preserve CSS-based superscript digits."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.current: dict | None = None
        self.stack: list[tuple[str, bool]] = []
        self.blocks: list[dict[str, str]] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        attrs_map = dict(attrs)
        if tag in BLOCK_TAGS:
            self.current = {"tag": tag, "class": attrs_map.get("class") or "", "parts": []}
            self.stack = []
            return
        if self.current is None:
            return
        classes = set((attrs_map.get("class") or "").split())
        is_sup = tag == "sup" or bool(classes & {"W9", "WA", "WB"})
        self.stack.append((tag, is_sup))
        if tag == "br":
            self.current["parts"].append(" ")

    def handle_endtag(self, tag: str) -> None:
        if self.current is None:
            return
        if tag in BLOCK_TAGS:
            raw = "".join(self.current["parts"])
            text = " ".join(raw.split())
            if text:
                self.blocks.append({
                    "tag": self.current["tag"],
                    "class": self.current["class"],
                    "text": text,
                })
            self.current = None
            self.stack = []
            return
        for index in range(len(self.stack) - 1, -1, -1):
            if self.stack[index][0] == tag:
                del self.stack[index:]
                break

    def handle_data(self, data: str) -> None:
        if self.current is None:
            return
        if any(is_sup for _, is_sup in self.stack):
            data = data.translate(SUPER_DIGITS)
        self.current["parts"].append(data)


def parse_export(
    path: Path,
    *,
    act_id: str,
    reported_url: str,
    expected_title: str,
    expected_requisites: str,
    edition_note: str,
) -> dict:
    raw = path.read_bytes()
    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [part for part in message.walk() if part.get_content_type() == "text/html"]
    if len(html_parts) != 1:
        raise ValueError(f"expected exactly one text/html MIME part, got {len(html_parts)}")
    part = html_parts[0]
    charset = part.get_content_charset() or "windows-1251"
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None:
        raise ValueError("MIME HTML part has no decodable payload")
    html = html_bytes.decode(charset, errors="strict")

    parser = BlockTextParser()
    parser.feed(html)
    parser.close()

    articles: list[dict[str, str | None]] = []
    sections: list[str] = []
    for index, block in enumerate(parser.blocks):
        text = block["text"]
        match = ARTICLE_RE.match(text)
        if match:
            title = match.group(2).strip()
            status_text = title
            if index + 1 < len(parser.blocks):
                next_text = parser.blocks[index + 1]["text"]
                if REPEALED_RE.match(next_text):
                    status_text = next_text
            if REPEALED_RE.match(status_text):
                disposition = "repealed"
            elif EXCLUDED_RE.match(status_text):
                disposition = "excluded"
            else:
                disposition = "active_or_unspecified"
            articles.append({
                "number": match.group(1),
                "heading": text,
                "title": title,
                "disposition": disposition,
                "disposition_evidence": (
                    status_text if disposition != "active_or_unspecified" else None
                ),
            })
        elif SECTION_RE.match(text):
            sections.append(text)

    if not articles:
        raise ValueError("no article headings recognized")

    text_all = "\n".join(block["text"] for block in parser.blocks)
    revision_mentions = [
        block["text"] for block in parser.blocks
        if ("261-ФЗ" in block["text"] and "26.07.2026" in block["text"])
        or ("58-ЗО" in block["text"] and "09.11.2026" in block["text"])
    ]
    if expected_title not in text_all:
        raise ValueError(f"expected document title not found: {expected_title}")
    identifier = expected_requisites.split("№")[-1].strip()
    if identifier not in path.name and identifier not in text_all:
        raise ValueError(
            f"expected act identifier is not present in the supplied filename or document: {identifier}"
        )

    disposition_counts = {
        state: sum(1 for article in articles if article["disposition"] == state)
        for state in ("active_or_unspecified", "repealed", "excluded")
    }
    return {
        "schema_version": 1,
        "act_id": act_id,
        "source_status": "analysis_preview_from_user_attachment_not_repository_archive",
        "source_file": path.name,
        "reported_download_url": reported_url,
        "transport_security": "unencrypted_http",
        "server_authentication": "not_authenticated_by_tls",
        "source_sha256": hashlib.sha256(raw).hexdigest(),
        "source_byte_length": len(raw),
        "container_media_type": message.get_content_type(),
        "html_media_type": part.get_content_type(),
        "html_charset": charset,
        "html_payload_sha256": hashlib.sha256(html_bytes).hexdigest(),
        "html_payload_byte_length": len(html_bytes),
        "document_title": expected_title,
        "document_requisites": expected_requisites,
        "edition_note": edition_note,
        "latest_amendment_mentions": revision_mentions,
        "parser": "tools/parse_official_export.py",
        "parser_semantics": {
            "superscript": "CSS classes W9/WA/WB and sup tags are preserved as Unicode superscript digits",
            "article_disposition": (
                "repealed/excluded is assigned only when explicitly stated in the heading "
                "or in the immediately following standalone repeal note; otherwise active_or_unspecified"
            ),
            "coverage_effect": (
                "none; preview does not advance coverage while raw exports are absent from the repository"
            ),
        },
        "counts": {
            "html_blocks": len(parser.blocks),
            "section_headings": len(sections),
            "article_heading_occurrences": len(articles),
            "article_dispositions": disposition_counts,
        },
        "sections": sections,
        "articles": articles,
    }


def summarize_preview(data: dict) -> dict:
    """Return the compact, reviewable outline committed under data/structure-preview/."""
    return {
        "schema_version": data["schema_version"],
        "act_id": data["act_id"],
        "source_status": data["source_status"],
        "source_file": data["source_file"],
        "reported_download_url": data["reported_download_url"],
        "transport_security": data["transport_security"],
        "server_authentication": data["server_authentication"],
        "source_sha256": data["source_sha256"],
        "document_title": data["document_title"],
        "document_requisites": data["document_requisites"],
        "edition_note": data["edition_note"],
        "parser": data["parser"],
        "parser_semantics": data["parser_semantics"],
        "counts": data["counts"],
        "sections": data["sections"],
        "articles": [
            {
                "number": article["number"],
                "title": article["title"],
                "disposition": article["disposition"],
            }
            for article in data["articles"]
        ],
        "latest_amendment_mention_count": len(data["latest_amendment_mentions"]),
        "latest_amendment_mentions": [
            mention[-240:] for mention in data["latest_amendment_mentions"]
        ],
    }


def main() -> int:
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument(
        "--summary",
        action="store_true",
        help="write the compact preview format used under data/structure-preview/",
    )
    cli.add_argument("source", type=Path)
    cli.add_argument("--act-id", required=True)
    cli.add_argument("--reported-url", required=True)
    cli.add_argument("--expected-title", required=True)
    cli.add_argument("--expected-requisites", required=True)
    cli.add_argument("--edition-note", required=True)
    cli.add_argument("--output", type=Path, required=True)
    args = cli.parse_args()
    data = parse_export(
        args.source,
        act_id=args.act_id,
        reported_url=args.reported_url,
        expected_title=args.expected_title,
        expected_requisites=args.expected_requisites,
        edition_note=args.edition_note,
    )
    args.output.parent.mkdir(parents=True, exist_ok=True)
    output_data = summarize_preview(data) if args.summary else data
    args.output.write_text(
        json.dumps(output_data, ensure_ascii=False, separators=(",", ":")) + "\n",
        encoding="utf-8",
    )
    print(json.dumps({
        "output": str(args.output),
        "counts": data["counts"],
        "source_sha256": data["source_sha256"],
    }, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
