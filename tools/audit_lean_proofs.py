#!/usr/bin/env python3
"""Reproducible, syntax-based inventory of Lean theorem and lemma proofs.

This tool classifies proof forms, not mathematical validity or legal adequacy.
Lean compilation remains the authority for kernel acceptance.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path
from typing import Iterable

ROOT = Path(__file__).resolve().parents[1]
IGNORED_DIRS = {".git", ".lake", "build", "vendor", "node_modules"}

DECL_RE = re.compile(
    r"(?m)^(?P<indent>[ \t]*)(?:(?:private|protected|noncomputable|unsafe|partial)\s+)*"
    r"(?P<kind>theorem|lemma)\s+(?P<name>[^\s:({]+)"
)
COMMAND_RE = re.compile(
    r"^(?P<indent>[ \t]*)(?:(?:private|protected|noncomputable|unsafe|partial)\s+)*"
    r"(?:theorem|lemma|def|abbrev|opaque|axiom|example|instance|structure|inductive|class|"
    r"namespace|section|end|open|export|attribute|variable|include|omit|set_option|"
    r"macro|syntax|elab|initialize|deriving|notation|infix|prefix|postfix)\b",
    re.M,
)
HYP_NAME_RE = re.compile(r"^(?:h(?:[A-Z_0-9].*)?|hyp|hypothesis|proof)$")
INTRO_RE = re.compile(
    r"(?m)^[ \t]*(?:[·*+\-]\s*)?(?:case\s+\w+\s*=>\s*)?"
    r"(?:all_goals\s+)?(?:intro|intros|rintro)\s+([^\n;]+)"
)

COMPUTE_TACTICS = ("decide", "native_decide", "rfl")
SIMPLIFY_TACTICS = ("simp", "simpa", "simp_all", "norm_num", "norm_cast")
AUTOMATION_TACTICS = (
    "aesop", "omega", "linarith", "nlinarith", "ring", "ring_nf", "positivity",
    "tauto", "trivial", "exact?", "apply?", "solve_by_elim", "bv_decide", "grind",
)
CONSTRUCTION_TACTICS = (
    "intro", "intros", "apply", "exact", "refine", "constructor", "cases", "rcases",
    "obtain", "exists", "use", "have", "let", "fun", "rw", "rewrite", "subst",
    "contradiction", "exfalso", "left", "right", "assumption",
)
STRUCTURAL_MARKERS = (
    ".valid", ".complete", ".length", "expectedprovisionids", "provisionids",
    "articlecoverage", "inventory", "coverage", "unique", "noduplicates",
)

CONTEXT_TACTIC_RE = re.compile(
    r"\b(?:simp_all|aesop|solve_by_elim|assumption|tauto|omega|linarith|"
    r"nlinarith|grind|positivity|contradiction)\b|"
    r"\bsimp(?:\s*\[[^]]*\])?\s+at\s+\*"
)


def mask_comments_and_strings(source: str) -> str:
    """Blank comments and string/char literals while preserving offsets/newlines."""
    out = list(source)
    i = 0
    n = len(source)
    block_depth = 0
    state = "code"

    def blank(pos: int) -> None:
        if out[pos] not in "\r\n":
            out[pos] = " "

    while i < n:
        ch = source[i]
        nxt = source[i + 1] if i + 1 < n else ""

        if state == "line_comment":
            if ch in "\r\n":
                state = "code"
            else:
                blank(i)
            i += 1
            continue

        if state == "block_comment":
            if ch == "/" and nxt == "-":
                blank(i)
                blank(i + 1)
                block_depth += 1
                i += 2
                continue
            if ch == "-" and nxt == "/":
                blank(i)
                blank(i + 1)
                block_depth -= 1
                i += 2
                if block_depth == 0:
                    state = "code"
                continue
            blank(i)
            i += 1
            continue

        if state in {"string", "char"}:
            if ch == "\\":
                blank(i)
                if i + 1 < n:
                    blank(i + 1)
                    i += 2
                else:
                    i += 1
                continue
            if (state == "string" and ch == '"') or (state == "char" and ch == "'"):
                blank(i)
                state = "code"
                i += 1
                continue
            blank(i)
            i += 1
            continue

        if ch == "-" and nxt == "-":
            blank(i)
            blank(i + 1)
            state = "line_comment"
            i += 2
            continue
        if ch == "/" and nxt == "-":
            blank(i)
            blank(i + 1)
            block_depth = 1
            state = "block_comment"
            i += 2
            continue
        if ch == '"':
            blank(i)
            state = "string"
            i += 1
            continue
        # Treat apostrophe as a char literal only with a closing quote two chars later.
        if ch == "'" and i + 2 < n and source[i + 2] == "'":
            blank(i)
            state = "char"
            i += 1
            continue
        i += 1

    return "".join(out)


def top_level_assign(source: str, start: int, end: int) -> int | None:
    """Find a declaration's top-level :=, ignoring nested binder/type groups."""
    depths = {"(": 0, "{": 0, "[": 0}
    closes = {")": "(", "}": "{", "]": "["}
    i = start
    while i < end - 1:
        ch = source[i]
        if ch in depths:
            depths[ch] += 1
        elif ch in closes:
            opener = closes[ch]
            depths[opener] = max(0, depths[opener] - 1)
        elif ch == ":" and source[i + 1] == "=" and not any(depths.values()):
            return i
        i += 1
    return None


def top_level_colon(source: str) -> int | None:
    """Find the theorem's result-type separator, outside explicit binders."""
    depths = {"(": 0, "{": 0, "[": 0}
    closes = {")": "(", "}": "{", "]": "["}
    for i, ch in enumerate(source):
        if ch in depths:
            depths[ch] += 1
        elif ch in closes:
            opener = closes[ch]
            depths[opener] = max(0, depths[opener] - 1)
        elif ch == ":" and not any(depths.values()):
            if i + 1 >= len(source) or source[i + 1] != "=":
                return i
    return None


BINDER_NAME_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_']*|«[^»]+»|_")


def find_binders(header: str) -> list[tuple[str, str]]:
    """Read explicit named parameters, including grouped and instance binders.

    The caller passes only the declaration header before its result type, so
    binders occurring inside a result type are not counted as inputs.
    """
    binders: list[tuple[str, str]] = []
    openings = {"(": ")", "{": "}", "[": "]"}
    closings = set(openings.values())
    i = 0
    while i < len(header):
        opening = header[i]
        if opening not in openings:
            i += 1
            continue

        stack = [openings[opening]]
        j = i + 1
        while j < len(header) and stack:
            char = header[j]
            if char in openings:
                stack.append(openings[char])
            elif char in closings and char == stack[-1]:
                stack.pop()
            j += 1

        if stack:
            i += 1
            continue

        inner = header[i + 1 : j - 1]
        colon = top_level_colon(inner)
        if colon is not None:
            names_text = inner[:colon].strip()
            names = BINDER_NAME_RE.findall(names_text)
            if names and " ".join(names) == " ".join(names_text.split()):
                binder_type = inner[colon + 1 :].strip()
                binders.extend(
                    (name, binder_type) for name in names if name != "_"
                )
        i = j

    return binders


def find_introduced_hypotheses(body: str) -> tuple[list[str], list[str], list[str]]:
    """Track named h-prefixed assumptions introduced by intro tactics and later uses."""
    introduced: list[str] = []
    referenced: list[str] = []
    for match in INTRO_RE.finditer(body):
        names = re.findall(r"[A-Za-z_][A-Za-z0-9_']*", match.group(1))
        for name in names:
            if HYP_NAME_RE.match(name) and name not in introduced:
                introduced.append(name)
                if re.search(
                    r"(?<![\w'])" + re.escape(name) + r"(?![\w'])",
                    body[match.end():],
                ):
                    referenced.append(name)
    return introduced, referenced, [name for name in introduced if name not in referenced]


def has_word(text: str, words: Iterable[str]) -> bool:
    return any(
        re.search(r"(?<![\w'])" + re.escape(word) + r"(?![\w'])", text)
        for word in words
    )


def classify_body(body: str) -> str:
    compact = " ".join(body.strip().split())
    if not compact:
        return "missing_body"
    if re.search(r"\b(?:sorry|admit)\b", compact):
        return "admitted"

    tactic_body = re.sub(r"^by\b", "", compact, count=1).strip()
    if re.fullmatch(
        r"(?:\{\s*)?(?:decide|native_decide|rfl)"
        r"(?:\s*\+\s*kernel)?(?:\s*;?\s*\})?",
        tactic_body,
    ):
        return "direct_evaluation"

    present = []
    if has_word(compact, COMPUTE_TACTICS):
        present.append("evaluation")
    if has_word(compact, SIMPLIFY_TACTICS):
        present.append("simplification")
    if has_word(compact, AUTOMATION_TACTICS):
        present.append("automation")
    if has_word(compact, CONSTRUCTION_TACTICS):
        present.append("construction")

    if len(present) > 1:
        return "mixed_script"
    if present:
        return {
            "evaluation": "evaluation_in_script",
            "simplification": "simplification",
            "automation": "automation",
            "construction": "construction",
        }[present[0]]
    return "term_proof_or_other"


def declaration_records(path: Path, source: str) -> list[dict]:
    masked = mask_comments_and_strings(source)
    matches = list(DECL_RE.finditer(masked))
    records: list[dict] = []

    command_lines = []
    for match in COMMAND_RE.finditer(masked):
        line_start = masked.rfind("\n", 0, match.start()) + 1
        indent = len(match.group("indent").expandtabs(8))
        command_lines.append((line_start, indent))

    for match in matches:
        line_start = masked.rfind("\n", 0, match.start()) + 1
        line_number = masked.count("\n", 0, match.start()) + 1
        indent = len(match.group("indent").expandtabs(8))
        end = len(masked)
        for command_start, command_indent in command_lines:
            if command_start > line_start and command_indent <= indent:
                end = command_start
                break

        assign = top_level_assign(masked, match.end(), end)
        if assign is None:
            header = masked[match.end() : end]
            body = ""
        else:
            header = masked[match.end() : assign]
            body = masked[assign + 2 : end]

        result_colon = top_level_colon(header)
        result_type = header[result_colon + 1 :].strip() if result_colon is not None else ""
        binder_header = header[:result_colon] if result_colon is not None else header
        binders = find_binders(binder_header)
        named_parameters = [name for name, _ in binders]
        referenced_parameters = [
            name for name in named_parameters
            if re.search(r"(?<![\w'])" + re.escape(name) + r"(?![\w'])", body)
        ]
        hypothesis_binders = [
            (name, typ) for name, typ in binders if HYP_NAME_RE.match(name)
        ]
        referenced_hypotheses = [
            name for name, _ in hypothesis_binders
            if re.search(r"(?<![\w'])" + re.escape(name) + r"(?![\w'])", body)
        ]
        structural = (
            any(
                marker in (match.group("name") + " " + result_type).lower()
                for marker in STRUCTURAL_MARKERS
            )
            or any(marker in result_type.lower() for marker in STRUCTURAL_MARKERS)
        )
        introduced, intro_referenced, intro_unreferenced = find_introduced_hypotheses(body)
        context_tactic = bool(CONTEXT_TACTIC_RE.search(body))
        records.append({
            "file": path.as_posix(),
            "line": line_number,
            "kind": match.group("kind"),
            "name": match.group("name"),
            "proof_form": classify_body(body),
            "structural_check_candidate": structural,
            "result_has_implication": "→" in result_type or "->" in result_type,
            "named_parameters": named_parameters,
            "referenced_parameters": referenced_parameters,
            "unreferenced_parameters": [
                name for name in named_parameters if name not in referenced_parameters
            ],
            "named_hypotheses": [name for name, _ in hypothesis_binders],
            "referenced_hypotheses": referenced_hypotheses,
            "unreferenced_named_hypotheses": [
                name for name, _ in hypothesis_binders if name not in referenced_hypotheses
            ],
            "context_sensitive_tactic_candidate": context_tactic,
            "unreferenced_binders_with_context_sensitive_tactic": (
                [name for name, _ in hypothesis_binders if name not in referenced_hypotheses]
                if context_tactic else []
            ),
            "introduced_hypotheses": introduced,
            "referenced_introduced_hypotheses": intro_referenced,
            "unreferenced_introduced_hypotheses": intro_unreferenced,
            "result_type": " ".join(result_type.split())[:300],
        })
    return records


def audit(root: Path) -> dict:
    files = sorted(
        path for path in root.rglob("*.lean")
        if not any(part in IGNORED_DIRS for part in path.relative_to(root).parts)
    )
    declarations: list[dict] = []
    axiom_declarations = 0
    sorry_admit_tokens = 0
    for path in files:
        relative = path.relative_to(root)
        source = path.read_text(encoding="utf-8")
        masked = mask_comments_and_strings(source)
        declarations.extend(declaration_records(relative, source))
        axiom_declarations += len(re.findall(
            r"(?m)^[ \t]*(?:(?:private|protected|unsafe)\s+)*axiom\b", masked
        ))
        sorry_admit_tokens += len(re.findall(r"\b(?:sorry|admit)\b", masked))

    proof_forms = Counter(row["proof_form"] for row in declarations)
    theorem_count = sum(row["kind"] == "theorem" for row in declarations)
    lemma_count = sum(row["kind"] == "lemma" for row in declarations)
    structural_count = sum(row["structural_check_candidate"] for row in declarations)
    implication_count = sum(row["result_has_implication"] for row in declarations)
    parameter_count = sum(bool(row["named_parameters"]) for row in declarations)
    referenced_parameter_count = sum(bool(row["referenced_parameters"]) for row in declarations)
    unreferenced_parameter_count = sum(bool(row["unreferenced_parameters"]) for row in declarations)
    hypothesis_count = sum(bool(row["named_hypotheses"]) for row in declarations)
    referenced_count = sum(bool(row["referenced_hypotheses"]) for row in declarations)
    unreferenced_count = sum(bool(row["unreferenced_named_hypotheses"]) for row in declarations)
    admitted = sum(row["proof_form"] == "admitted" for row in declarations)
    intro_binder_count = sum(bool(row["introduced_hypotheses"]) for row in declarations)
    intro_referenced_count = sum(bool(row["referenced_introduced_hypotheses"]) for row in declarations)
    intro_unreferenced_count = sum(bool(row["unreferenced_introduced_hypotheses"]) for row in declarations)
    contextual_review_candidates = sum(bool(row["unreferenced_binders_with_context_sensitive_tactic"]) for row in declarations)

    return {
        "schema_version": 2,
        "scope": "all *.lean files below repository root, excluding generated build/vendor directories",
        "classification_warning": (
            "Syntactic audit only. It does not establish semantic dependence on hypotheses, "
            "truth of a legal interpretation, or quality of the encoded model. Review flags "
            "are candidates, not proofs of defects. Lean compilation is checked separately."
        ),
        "files_scanned": len(files),
        "declarations": {
            "total": len(declarations),
            "theorem": theorem_count,
            "lemma": lemma_count,
        },
        "proof_forms": dict(sorted(proof_forms.items())),
        "signals": {
            "structural_check_candidates": structural_count,
            "result_types_with_implication": implication_count,
            "with_explicit_named_parameters": parameter_count,
            "with_explicitly_referenced_named_parameters": referenced_parameter_count,
            "with_unreferenced_named_parameters": unreferenced_parameter_count,
            "with_named_hypothesis_binders": hypothesis_count,
            "with_explicitly_referenced_named_hypotheses": referenced_count,
            "with_unreferenced_named_hypothesis_binders": unreferenced_count,
            "with_intro_introduced_hypotheses": intro_binder_count,
            "with_referenced_intro_introduced_hypotheses": intro_referenced_count,
            "with_unreferenced_intro_introduced_hypotheses": intro_unreferenced_count,
            "declarations_with_unreferenced_binders_and_context_sensitive_tactics": contextual_review_candidates,
            "admitted_or_sorry_theorems": admitted,
            "axiom_declarations": axiom_declarations,
            "sorry_or_admit_tokens_in_lean_code": sorry_admit_tokens,
        },
        "records": declarations,
    }


def markdown_report(report: dict) -> str:
    forms = report["proof_forms"]
    signals = report["signals"]
    lines = [
        "# Lean proof-form audit",
        "",
        f"- Lean files scanned: **{report['files_scanned']}**",
        f"- Theorem declarations: **{report['declarations']['theorem']}**",
        f"- Lemma declarations: **{report['declarations']['lemma']}**",
        f"- Total declarations: **{report['declarations']['total']}**",
        "",
        "## Proof forms (syntactic classification)",
        "",
        "| Form | Count |",
        "|---|---:|",
    ]
    for name, count in sorted(forms.items()):
        lines.append(f"| {name} | {count} |")
    lines += [
        "",
        "## Review signals",
        "",
        f"- Structural-check candidates: **{signals['structural_check_candidates']}**",
        f"- Result types containing implication: **{signals['result_types_with_implication']}**",
        f"- Declarations with explicit named parameters (not necessarily assumptions): **{signals['with_explicit_named_parameters']}**",
        f"- Those explicitly referenced in proof text: **{signals['with_explicitly_referenced_named_parameters']}**",
        f"- Those not textually referenced in proof text (review signal only): **{signals['with_unreferenced_named_parameters']}**",
        f"- Declarations with named hypothesis binders: **{signals['with_named_hypothesis_binders']}**",
        f"- Declarations explicitly referencing named hypotheses in proof text: **{signals['with_explicitly_referenced_named_hypotheses']}**",
        f"- Declarations with unreferenced named hypothesis binders: **{signals['with_unreferenced_named_hypothesis_binders']}**",
        f"- Declarations introducing named hypotheses in proof scripts: **{signals['with_intro_introduced_hypotheses']}**",
        f"- Those explicitly referencing an introduced hypothesis later in the proof: **{signals['with_referenced_intro_introduced_hypotheses']}**",
        f"- Those with an introduced hypothesis not referenced later: **{signals['with_unreferenced_intro_introduced_hypotheses']}**",
        f"- Declarations with binders not textually named but with context-sensitive tactics (manual review, not proof of unused assumptions): **{signals['declarations_with_unreferenced_binders_and_context_sensitive_tactics']}**",
        f"- Theorem / lemma declarations containing sorry or admit: **{signals['admitted_or_sorry_theorems']}**",
        f"- Explicit axiom declarations: **{signals['axiom_declarations']}**",
        f"- sorry / admit tokens in Lean code: **{signals['sorry_or_admit_tokens_in_lean_code']}**",
        "",
        "> Interpretation limit: this report classifies proof syntax. It does not determine whether a hypothesis is semantically essential, whether a theorem captures the full legal prescription, or whether the encoded interpretation is legally correct. A structural Coverage.valid theorem is not counted as a substantive legal proof merely because it is a theorem.",
        "",
    ]
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--json-out", type=Path)
    parser.add_argument("--markdown-out", type=Path)
    args = parser.parse_args()

    report = audit(args.root.resolve())
    if args.json_out:
        args.json_out.write_text(
            json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
    if args.markdown_out:
        args.markdown_out.write_text(markdown_report(report), encoding="utf-8")
    print(markdown_report(report))
    if report["signals"]["sorry_or_admit_tokens_in_lean_code"]:
        print("WARNING: sorry/admit terms were found in Lean code.", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
