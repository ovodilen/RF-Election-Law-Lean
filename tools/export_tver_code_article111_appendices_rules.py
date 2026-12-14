from __future__ import annotations

import argparse
import csv
import hashlib
import html
import io
import json
import re
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META_PATH = ROOT / "data/tver_code_article111_appendices_metadata.json"
SOURCE_SHA = "0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747"
HTML_SHA = "0c69fce565192c19ff3318e6945390037240651b4da364a5fdd2fbd67a2c196b"
SOURCE_LENGTH = 1_316_092
HTML_LENGTH = 1_303_598


def load_metadata() -> dict:
    return json.loads(META_PATH.read_text(encoding="utf-8"))


def source_records(data: dict) -> list[dict]:
    records = [{
        "source_block_index": data["article"]["source_block_index"],
        "kind": "article_status",
        "article_label": "111",
        "text": data["article"]["source_heading"],
    }]
    for item in data["closing_metadata"]:
        records.append({
            "source_block_index": item["source_block_index"],
            "kind": "closing_" + item["kind"],
            "text": item["text"],
        })
    for appendix in data["appendices"]:
        for item in appendix["source_blocks"]:
            records.append({
                "source_block_index": item["source_block_index"],
                "appendix_number": appendix["appendix_number"],
                "kind": item["kind"],
                "text": item["text"],
            })
    return sorted(records, key=lambda item: item["source_block_index"])


def extract_source_blocks(data: dict) -> list[str]:
    raw = (ROOT / data["source"]["path"]).read_bytes()
    if len(raw) != SOURCE_LENGTH or hashlib.sha256(raw).hexdigest() != SOURCE_SHA:
        raise ValueError("Source MHTML size or SHA-256 mismatch")
    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_part = next((part for part in message.walk() if part.get_content_type() == "text/html"), None)
    if html_part is None:
        raise ValueError("MHTML has no text/html part")
    payload = html_part.get_payload(decode=True)
    if payload is None or len(payload) != HTML_LENGTH or hashlib.sha256(payload).hexdigest() != HTML_SHA:
        raise ValueError("HTML payload size or SHA-256 mismatch")
    document = payload.decode(html_part.get_content_charset() or "windows-1251")
    blocks = []
    pattern = re.compile(r"<(p|h[1-6]|pre)\b[^>]*>(.*?)</\1\s*>", re.I | re.S)
    for match in pattern.finditer(document):
        text = re.sub(r"<[^>]*>", " ", match.group(2))
        blocks.append(re.sub(r"\s+", " ", html.unescape(text)).strip())

    records = source_records(data)
    indices = [item["source_block_index"] for item in records]
    if len(indices) != len(set(indices)) or len(indices) != 86:
        raise ValueError("Package block inventory must contain 86 unique source blocks")
    for item in records:
        index = item["source_block_index"]
        if index >= len(blocks) or blocks[index] != item["text"]:
            actual = blocks[index] if index < len(blocks) else "<missing>"
            raise ValueError(f"Source block {index} mismatch: {actual!r}")

    expected_indices = set(indices)
    expected_nonempty = {i for i in range(2349, 2487) if blocks[i]}
    if expected_indices != expected_nonempty:
        raise ValueError("Package does not assign every non-empty source block exactly once")
    absent = set(data["scope"]["absent_article_labels"])
    for block in blocks:
        normalized = re.sub(r"\s+", " ", block).strip()
        for label in absent:
            if re.match(rf"^Статья\s*{label}\b", normalized):
                raise ValueError(f"Unexpected Article {label} heading in source")
    return blocks


def render_lean(data: dict) -> str:
    q = lambda value: json.dumps(value, ensure_ascii=False)
    status = {"active": ".active", "repealed": ".repealed", "excluded": ".excluded"}
    lines = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw.TverElectionCode",
        "open RFElectionLaw.LegalNorm",
        "",
        "/-!",
        "Structural inventory of final Article 111 and Appendices 1–9 of the supplied Tver Election Code MHTML.",
        f"Source bytes: {data['source']['source_byte_length']}; SHA-256: {SOURCE_SHA}.",
        "The user-supplied MHTML was reported as retrieved over unencrypted HTTP; it is not an authenticated official TLS capture.",
        "Article 111 is repealed. The source proceeds to Appendices 1–9 and contains no Article 112–120 headings.",
        "Appendices 1–8 are repealed or excluded; Appendix 9 is retained as a form, not misrepresented as substantive Norm declarations.",
        "Lean validates inventory counts and internal structure only; it does not prove statutory interpretation or legal currency.",
        "-/",
        "",
        "def tverArticle111Coverage : ArticleCoverage := {",
        "  articleNumber := 111,",
        '  articleLabel := "111",',
        '  expectedProvisionIds := ["article-111/article-status"],',
        "  provisions := [",
        '    { id := "article-111/article-status", status := .repealed, rules := [] }',
        "  ]",
        "}",
        "",
        "theorem tverArticle111Coverage_complete : tverArticle111Coverage.complete = true := by decide",
        "theorem tverArticle111Coverage_valid : tverArticle111Coverage.valid = true := by decide",
        "",
        "structure TverCodeAppendixCoverage where",
        "  appendixNumber : Nat",
        "  status : ProvisionStatus",
        "  sourceHeading : String",
        "  title : String",
        "  statusText : String",
        "  sourceBlockIndices : List Nat",
        "  deriving Repr",
        "",
        "structure TverCodeAppendixSourceBlock where",
        "  appendixNumber : Nat",
        "  sourceBlockIndex : Nat",
        "  kind : String",
        "  text : String",
        "  deriving Repr",
        "",
        "structure TverCodeAppendixFormField where",
        "  fieldId : String",
        "  description : String",
        "  sourceBlockIndices : List Nat",
        "  deriving Repr",
        "",
        "structure TverCodeClosingMetadata where",
        "  sourceBlockIndex : Nat",
        "  kind : String",
        "  text : String",
        "  deriving Repr",
        "",
        "def tverCodeAppendices1_9 : List TverCodeAppendixCoverage := [",
    ]
    for index, appendix in enumerate(data["appendices"]):
        source_indices = ", ".join(str(item["source_block_index"]) for item in appendix["source_blocks"])
        lines.append(
            f"  {{ appendixNumber := {appendix['appendix_number']}, status := {status[appendix['status']]}, "
            f"sourceHeading := {q(appendix['source_heading'])}, title := {q(appendix['title'])}, "
            f"statusText := {q(appendix['status_text'] or '')}, sourceBlockIndices := [{source_indices}] }}"
            + ("," if index + 1 < len(data["appendices"]) else "")
        )
    lines += [" ]", "", "def tverCodeAppendixSourceBlocks : List TverCodeAppendixSourceBlock := ["]
    source_blocks = [
        (appendix["appendix_number"], block)
        for appendix in data["appendices"] for block in appendix["source_blocks"]
    ]
    source_blocks.sort(key=lambda pair: pair[1]["source_block_index"])
    for index, (appendix_number, block) in enumerate(source_blocks):
        lines.append(
            f"  {{ appendixNumber := {appendix_number}, sourceBlockIndex := {block['source_block_index']}, "
            f"kind := {q(block['kind'])}, text := {q(block['text'])} }}"
            + ("," if index + 1 < len(source_blocks) else "")
        )
    lines += [" ]", "", "def tverCodeAppendix9FormFields : List TverCodeAppendixFormField := ["]
    fields = next(item for item in data["appendices"] if item["appendix_number"] == 9)["form_fields"]
    for index, field in enumerate(fields):
        indices = ", ".join(str(item) for item in field["source_block_indices"])
        lines.append(
            f"  {{ fieldId := {q(field['field_id'])}, description := {q(field['description'])}, "
            f"sourceBlockIndices := [{indices}] }}"
            + ("," if index + 1 < len(fields) else "")
        )
    lines += [" ]", "", "def tverCodeClosingMetadata : List TverCodeClosingMetadata := ["]
    for index, item in enumerate(data["closing_metadata"]):
        lines.append(
            f"  {{ sourceBlockIndex := {item['source_block_index']}, kind := {q(item['kind'])}, text := {q(item['text'])} }}"
            + ("," if index + 1 < len(data["closing_metadata"]) else "")
        )
    package_indices = ", ".join(str(item["source_block_index"]) for item in source_records(data))
    lines += [
        " ]", "",
        "def tverCodeArticle111AppendicesCoverage : List ArticleCoverage := [tverArticle111Coverage]",
        "",
        f"def tverCodeArticle111AppendicesPackageSourceBlockIndices : List Nat := [{package_indices}]",
        "",
        "theorem tverCodeArticle111Appendices_article_count : tverCodeArticle111AppendicesCoverage.length = 1 := by decide",
        "theorem tverCodeArticle111Appendices_valid : tverCodeArticle111AppendicesCoverage.all ArticleCoverage.valid = true := by decide",
        "theorem tverCodeArticle111Appendices_appendix_count : tverCodeAppendices1_9.length = 9 := by decide",
        "theorem tverCodeArticle111Appendices_active_appendix_count : (tverCodeAppendices1_9.filter (fun a => decide (a.status = .active))).length = 1 := by decide",
        "theorem tverCodeArticle111Appendices_repealed_appendix_count : (tverCodeAppendices1_9.filter (fun a => decide (a.status = .repealed))).length = 5 := by decide",
        "theorem tverCodeArticle111Appendices_excluded_appendix_count : (tverCodeAppendices1_9.filter (fun a => decide (a.status = .excluded))).length = 3 := by decide",
        "theorem tverCodeArticle111Appendices_source_block_count : tverCodeAppendixSourceBlocks.length = 81 := by decide",
        "theorem tverCodeArticle111Appendices_source_block_indices_nodup : tverCodeArticle111AppendicesPackageSourceBlockIndices.Nodup := by decide",
        "theorem tverCodeArticle111Appendices_package_source_block_count : tverCodeArticle111AppendicesPackageSourceBlockIndices.length = 86 := by decide",
        "theorem tverCodeArticle111Appendices_form_field_group_count : tverCodeAppendix9FormFields.length = 14 := by decide",
        "theorem tverCodeArticle111Appendices_closing_metadata_count : tverCodeClosingMetadata.length = 4 := by decide",
        "",
        "end RFElectionLaw.TverElectionCode", "",
    ]
    return "\n".join(lines)


def render(data: dict) -> dict[str, str]:
    article = data["article"]
    rule = {
        "act_id": data["act_id"],
        "article_number": str(article["article_number"]),
        "article_label": article["article_label"],
        "provision_id": "article-111/article-status",
        "provision_kind": "article_status",
        "status": article["status"],
        "quote": article["source_heading"],
        "source_block_index": article["source_block_index"],
        "source_path": data["source"]["path"],
        "source_sha256": SOURCE_SHA,
    }
    stream = io.StringIO(newline="")
    writer = csv.DictWriter(stream, fieldnames=list(rule), lineterminator="\n")
    writer.writeheader()
    writer.writerow(rule)
    jsonl = lambda items: "".join(
        json.dumps(item, ensure_ascii=False, separators=(",", ":")) + "\n" for item in items
    )
    appendix_rows = [{
        "act_id": data["act_id"],
        "appendix_number": item["appendix_number"],
        "status": item["status"],
        "source_heading": item["source_heading"],
        "title": item["title"],
        "status_text": item["status_text"],
        "source_block_count": len(item["source_blocks"]),
        "form_field_group_count": len(item["form_fields"]),
        "source_path": data["source"]["path"],
        "source_sha256": SOURCE_SHA,
    } for item in data["appendices"]]
    amendments = [{"act_id": data["act_id"], **item} for item in data["official_amendment_references"]]
    summary = {
        "schema_version": 1,
        "act_id": data["act_id"],
        "package": data["package"],
        "as_of": data["as_of"],
        "citation": data["citation"],
        "source": data["source"],
        "formalization_status": data["status"],
        "coverage_stage": data["coverage_stage"],
        "scope": data["scope"],
        "counts": data["counts"],
        "appendix_statuses": appendix_rows,
        "official_amendment_reference_count": len(amendments),
        "legal_interpretation_proven": False,
        "notes": data["notes"],
    }
    return {
        "RFElectionLaw/TverElectionCode/Article111_Appendices.lean": render_lean(data),
        "results/tver-code-article111-appendices-rules.jsonl": jsonl([rule]),
        "results/tver-code-article111-appendices-rules.csv": stream.getvalue(),
        "results/tver-code-article111-appendices-appendices.jsonl": jsonl(appendix_rows),
        "results/tver-code-article111-appendices-source-structure.jsonl": jsonl(source_records(data)),
        "results/tver-code-article111-appendices-amendment-evidence.jsonl": jsonl(amendments),
        "results/tver-code-article111-appendices-summary.json": json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    data = load_metadata()
    extract_source_blocks(data)
    outputs = render(data)
    mismatches = []
    for relative, content in outputs.items():
        path = ROOT / relative
        if args.check:
            if not path.exists() or path.read_text(encoding="utf-8") != content:
                mismatches.append(relative)
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8", newline="\n")
    if mismatches:
        raise SystemExit("Generated outputs differ: " + ", ".join(mismatches))
    print("Article 111 and Appendices 1–9 outputs are reproducible." if args.check else
          json.dumps(data["counts"], ensure_ascii=False))


if __name__ == "__main__":
    main()
