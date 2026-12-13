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
SOURCE = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht"
MANIFEST = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json"
SOURCE_SHA = "0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747"
HTML_SHA = "0c69fce565192c19ff3318e6945390037240651b4da364a5fdd2fbd67a2c196b"
ARTICLE_LABELS = ["98", "99", "100"]
ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*)\s*\.\s*(.*)$", re.I)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
EDITORIAL_RE = re.compile(r"^\s*\((?:наименовани[ея]|статья|в редакции|дополнен|дополнена|утратил силу)[\s\S]*", re.I)


def extract_blocks(source_html: str) -> list[str]:
    blocks: list[str] = []
    pattern = re.compile(r"<(p|h[1-6]|pre)\b([^>]*)>([\s\S]*?)</\1\s*>", re.I)
    supers = str.maketrans("0123456789", "⁰¹²³⁴⁵⁶⁷⁸⁹")
    for match in pattern.finditer(source_html):
        fragment = match.group(3)

        def preserve(match: re.Match[str]) -> str:
            tag, attrs, inner = match.group(1), match.group(2), match.group(3)
            if tag.lower() == "sup" or re.search(r"\bclass\s*=\s*['\"][^'\"]*\b(?:W9|WA|WB)\b", attrs, re.I):
                return inner.translate(supers)
            return inner

        fragment = re.sub(r"<(sup|span)\b([^>]*)>([\s\S]*?)</\1\s*>", preserve, fragment, flags=re.I)
        fragment = re.sub(r"<br\b[^>]*>", " ", fragment, flags=re.I)
        fragment = re.sub(r"<(script|style)\b[\s\S]*?</\1\s*>", " ", fragment, flags=re.I)
        plain = re.sub(r"<[^>]*>", " ", fragment)
        value = " ".join(html.unescape(plain).split())
        if value:
            blocks.append(value)
    return blocks


def norm_kind(text: str) -> str:
    if re.search(r"не\s+вправе|не\s+имеют\s+права|не\s+имеет\s+права|не\s+допускается|запрещ", text, re.I):
        return "prohibition"
    if re.search(r"\b(?:обязан|обязаны|должен|должны|должно)\b", text, re.I):
        return "duty"
