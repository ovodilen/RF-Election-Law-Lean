import csv, hashlib, json, sys, tempfile, unittest
from email import policy
from email.parser import BytesParser
from html.parser import HTMLParser
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from export_articles17_19_rules import ARTICLES, SOURCE_SHA256, export, load_rules

class Articles17To19RulesTests(unittest.TestCase):
    def test_inventory_contains_all_55_provisions_in_text_order(self):
        for article, numbers in ARTICLES.items():
            rules=load_rules(ROOT,article)
            self.assertEqual(len(rules),{17:24,18:14,19:17}[article])
            self.assertEqual([r["provision_id"] for r in rules],[f"article-{article}/paragraph-{n}" for n in numbers])
        self.assertEqual(sum(map(len,ARTICLES.values())),55)
    def test_source_digest_and_http_provenance_are_explicit(self):
        for article in ARTICLES:
            for r in load_rules(ROOT,article):
                s=r["source"]; self.assertEqual(s["sha256"],SOURCE_SHA256)
                self.assertEqual(s["transport_security"],"unencrypted_http")
                self.assertIs(s["server_authenticated_by_tls"],False); self.assertIsNone(s["source_path"])
                self.assertEqual(r["current_text_cross_check"]["status"],"secondary_reference_cross_check_only")
                self.assertEqual(r["current_text_cross_check"]["edition_date_reported"],"2026-07-26")
    def test_archived_user_copy_matches_registered_digest(self):
        source=ROOT/"sources"/"user-provided"/"2026-12-11"/"fz-67-2002.mht"
        self.assertTrue(source.is_file())
        self.assertEqual(hashlib.sha256(source.read_bytes()).hexdigest(),SOURCE_SHA256)
    def test_quotes_are_exact_fragments_of_the_archived_user_source(self):
        source=ROOT/"sources"/"user-provided"/"2026-12-11"/"fz-67-2002.mht"
        message=BytesParser(policy=policy.default).parsebytes(source.read_bytes())
        part=next(p for p in message.walk() if p.get_content_type()=="text/html")
        html=part.get_payload(decode=True).decode(part.get_content_charset() or "windows-1251",errors="replace")
        class TextOnly(HTMLParser):
            def __init__(self):
                super().__init__(); self.parts=[]
            def handle_data(self,data):
                self.parts.append(data)
        parser=TextOnly(); parser.feed(html)
        normalize=lambda value:" ".join(value.replace(chr(160)," ").split())
        source_text=normalize(" ".join(parser.parts))
        for article in ARTICLES:
            for r in load_rules(ROOT,article):
                self.assertTrue(r["quote"].strip(),r["rule_id"])
                self.assertIn(normalize(r["quote"]),source_text,r["rule_id"])
                self.assertGreaterEqual(len(r["formal_rule"]["rule"]),10)
                self.assertTrue(r["limitations"])
    def test_repealed_provisions_are_historical_not_current_rules(self):
        repealed={(a,r["provision_id"]) for a in ARTICLES for r in load_rules(ROOT,a) if r["status"]=="repealed_provision_retained_for_history"}
        self.assertEqual(repealed,{(17,"article-17/paragraph-17.1"),(18,"article-18/paragraph-6")})
    def test_every_rule_points_to_a_lean_declaration(self):
        for article in ARTICLES:
            source=(ROOT/"RFElectionLaw"/f"Article{article}.lean").read_text(encoding="utf-8")
            for r in load_rules(ROOT,article):
                for declaration in r["lean"]["declarations"]: self.assertIn(declaration,source,(r["rule_id"],declaration))
    def test_export_is_deterministic_and_does_not_promote_coverage(self):
        with tempfile.TemporaryDirectory() as d:
            root=Path(d); (root/"results").mkdir()
            for a in ARTICLES:
                (root/"results"/f"article{a}-rules.jsonl").write_text((ROOT/"results"/f"article{a}-rules.jsonl").read_text(encoding="utf-8"),encoding="utf-8")
            first=export(root)
            output={p.name:p.read_bytes() for p in (root/"results").glob("*") if p.suffix in {".csv",".json"}}
            second=export(root)
            self.assertEqual(first,second)
            self.assertEqual(output,{p.name:p.read_bytes() for p in (root/"results").glob("*") if p.suffix in {".csv",".json"}})
            self.assertEqual(first["rule_count"],55); self.assertEqual(first["provisional_rule_count"],53)
            self.assertEqual(first["repealed_provision_count"],2)
            self.assertEqual(first["coverage_effect"],"none; 67-FZ remains locator_recorded")

if __name__=="__main__": unittest.main()
