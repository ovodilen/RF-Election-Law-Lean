import tempfile
import unittest
from email.message import EmailMessage
from pathlib import Path

from tools.parse_official_export import parse_export


class ParseOfficialExportTests(unittest.TestCase):
    def make_export(self, html: str, name: str = "export-67-ФЗ.mht") -> Path:
        outer = EmailMessage()
        outer.set_type("multipart/related")
        part = EmailMessage()
        part.set_content(html, subtype="html", charset="windows-1251", cte="quoted-printable")
        outer.attach(part)
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        path = Path(temp.name) / name
        path.write_bytes(outer.as_bytes())
        return path

    def parse(self, path: Path):
        return parse_export(
            path,
            act_id="fz-67-2002",
            reported_url="http://pravo.gov.ru/proxy/ips/?savertf=&nd=102076507&page=all",
            expected_title="Тестовый закон",
            expected_requisites="Федеральный закон от 12.06.2002 № 67-ФЗ",
            edition_note="fixture",
        )

    def test_preserves_superscript_article_numbers_and_decimal_numbers(self):
        path = self.make_export(
            "<html><h3>Тестовый закон</h3>"
            '<p>Статья 10<span class="W9">1</span>. Верхний индекс</p>'
            "<p>Статья 106.1. Составной номер</p></html>"
        )
        articles = self.parse(path)["articles"]
        self.assertEqual([item["number"] for item in articles], ["10¹", "106.1"])

    def test_repeal_note_in_following_paragraph_is_attached_to_article(self):
        path = self.make_export(
            "<html><h3>Тестовый закон</h3>"
            "<p>Статья 24.</p>"
            "<p>(Статья утратила силу - Федеральный закон от 01.01.2020 № 1-ФЗ)</p>"
            "</html>"
        )
        article = self.parse(path)["articles"][0]
        self.assertEqual(article["disposition"], "repealed")
        self.assertIn("утратила силу", article["disposition_evidence"])

    def test_ordinary_title_containing_word_exclusion_is_not_marked_excluded(self):
        path = self.make_export(
            "<html><h3>Тестовый закон</h3>"
            "<p>Статья 71. Исключение из правила регистрации</p></html>"
        )
        article = self.parse(path)["articles"][0]
        self.assertEqual(article["disposition"], "active_or_unspecified")

    def test_explicit_exclusion_in_heading_is_preserved(self):
        path = self.make_export(
            "<html><h3>Тестовый закон</h3>"
            "<p>Статья 107. (Исключена - Закон от 01.01.2020 № 1-ФЗ)</p></html>"
        )
        self.assertEqual(self.parse(path)["articles"][0]["disposition"], "excluded")

    def test_rejects_wrong_document_title(self):
        path = self.make_export("<html><h3>Другой закон</h3><p>Статья 1. Проверка</p></html>")
        with self.assertRaisesRegex(ValueError, "document title"):
            self.parse(path)


if __name__ == "__main__":
    unittest.main()
