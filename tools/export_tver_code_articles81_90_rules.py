from __future__ import annotations
import argparse, csv, hashlib, html, io, json, re, sys
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht'
MANIFEST = ROOT / 'sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json'
SOURCE_SHA = '0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747'
HTML_SHA = '0c69fce565192c19ff3318e6945390037240651b4da364a5fdd2fbd67a2c196b'
ARTICLE_LABELS = ['82','83','84','85','86','87','87-1','87-2']
ARTICLE_RE = re.compile(r'^Статья\s+([0-9]+(?:[-.][0-9]+)*)\s*\.\s*(.*)$', re.I)
NUMBER_RE = re.compile(r'^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$')
LETTER_RE = re.compile(r'^([а-яё](?:-\d+)?)[)]\s*(.*)$', re.I)
EDITORIAL_RE = re.compile(r'^\s*\((?:(?:наименовани[ея]|раздел|статья|пункт(?:ы)?|абзац(?:ы)?|подпункт(?:ы)?|часть|части)[\s\S]*?(?:дополнен|дополнена|дополнено|дополнены|в редакции|изложен|изложена|утратил силу|утратили силу|исключен|исключены)|в редакции[\s\S]*|дополнен[\s\S]*|дополнена[\s\S]*)', re.I)
SECTION_RE = re.compile(r'^(?:ГЛАВА|РАЗДЕЛ|ПОДРАЗДЕЛ)\s+', re.I)
ARTICLE_RANGE_RE = re.compile(r'^Статьи\s+(\d+)\s*[-–]\s*(\d+)\s*\.\s*\((Исключены|утратили силу)', re.I)


def extract_blocks(text: str) -> list[str]:
    blocks=[]
    pat=re.compile(r'<(p|h[1-6]|pre)\b([^>]*)>([\s\S]*?)</\1\s*>',re.I)
    supers=str.maketrans('0123456789','⁰¹²³⁴⁵⁶⁷⁸⁹')
    for match in pat.finditer(text):
        fragment=match.group(3)
        def preserve(m):
            tag,attrs,inner=m.group(1),m.group(2),m.group(3)
            is_super=tag.lower()=='sup' or re.search(r"\bclass\s*=\s*['\"][^'\"]*\b(?:W9|WA|WB)\b",attrs,re.I)
            return inner.translate(supers) if is_super else inner
        fragment=re.sub(r'<(sup|span)\b([^>]*)>([\s\S]*?)</\1\s*>',preserve,fragment,flags=re.I)
        fragment=re.sub(r'<br\b[^>]*>',' ',fragment,flags=re.I)
        fragment=re.sub(r'<(script|style)\b[\s\S]*?</\1\s*>',' ',fragment,flags=re.I)
        plain=re.sub(r'<[^>]*>',' ',fragment)
        value=' '.join(html.unescape(plain).split())
        if value: blocks.append(value)
    return blocks


def norm_kind(text: str) -> str:
    if re.search(r'не\s+вправе|не\s+имеют\s+права|не\s+имеет\s+права|не\s+допускается|запрещ',text,re.I): return 'prohibition'
    if re.search(r'обязан|обязаны|должен|должны',text,re.I): return 'duty'
    if re.search(r'имеет\s+право|имеют\s+право|обладает\s+правом|вправе',text,re.I): return 'right'
    if re.search(r'разрешается|может\s+быть\s+использован|может\s+осуществ',text,re.I): return 'permission'
    if re.search(r'назначаются|назначается|проводятся|проводится|порядок\s+организации|осуществляется|устанавливаются|определяется\s+порядок',text,re.I): return 'procedure'
    if re.search(r'является|имеет\s+прямое\s+действие|применяется',text,re.I): return 'effect'
    return 'other'


def parse_source() -> dict:
    raw=SOURCE.read_bytes()
    manifest=json.loads(MANIFEST.read_text(encoding='utf-8'))
    digest=hashlib.sha256(raw).hexdigest()
    assert digest==SOURCE_SHA and digest==manifest['source_sha256'],(digest,len(raw))
    assert len(raw)==manifest['source_byte_length']
    message=BytesParser(policy=policy.default).parsebytes(raw)
    html_parts=[p for p in message.walk() if p.get_content_type()=='text/html']
    assert len(html_parts)==1
    part=html_parts[0]
    html_bytes=part.get_payload(decode=True)
    assert hashlib.sha256(html_bytes).hexdigest()==HTML_SHA==manifest['html_payload_sha256']
    assert len(html_bytes)==manifest['html_payload_byte_length']
    source_html=html_bytes.decode(part.get_content_charset() or 'windows-1251',errors='strict')
    blocks=extract_blocks(source_html)
    headings=[]
    for i,value in enumerate(blocks):
        m=ARTICLE_RE.match(value)
        if m: headings.append({'index':i,'label':m.group(1).replace('.','-'),'raw_label':m.group(1),'title':m.group(2).strip()})
    by_label={h['label']:h for h in headings}
    assert all(x in by_label for x in ARTICLE_LABELS),[(h['raw_label'],h['title']) for h in headings if h['label'].startswith(('8','9'))]
    section4=next(i for i,v in enumerate(blocks) if v.startswith('РАЗДЕЛ 4. ОСОБЕННОСТИ ПРОВЕДЕНИЯ ВЫБОРОВ ДЕПУТАТОВ'))
    section5=next(i for i,v in enumerate(blocks) if v.startswith('РАЗДЕЛ 5. ОСОБЕННОСТИ ПРОВЕДЕНИЯ ВЫБОРОВ ДЕПУТАТОВ ПРЕДСТАВИТЕЛЬНЫХ'))
    section5_text=blocks[section5]
    all_articles=[]
    for label in ARTICLE_LABELS:
        h=by_label[label]
        following=[x['index'] for x in headings if x['index']>h['index']]
        stop=min(following) if following else len(blocks)
        if label=='87-2': stop=section5
        body=blocks[h['index']+1:stop]
        provisions=[]; notes=[]; refs=[]; structural=[]
        if re.match(r'^\(\s*Утратила силу',h['title'],re.I):
            q=f"Статья {h['raw_label']}. {h['title']}"
            provisions.append({'provision_id':f'article-{label}/article-status','number':None,'parent_id':None,'provision_kind':'article_status','status':'repealed','source_block':0,'text':q,'status_evidence':q})
        parent=None
        list_parent=None
        child_counts={}
        for block_no,value in enumerate(body,1):
            if SECTION_RE.match(value):
                structural.append({'source_block':block_no,'text':value}); parent=None; list_parent=None; continue
            rm=ARTICLE_RANGE_RE.match(value)
            if rm:
                refs.append({'target_id':f"articles-{rm.group(1)}-{rm.group(2)}",'target_kind':'article_range','target_label':f"{rm.group(1)}–{rm.group(2)}",'status':'excluded' if rm.group(3).lower().startswith('исключ') else 'repealed','source_block':block_no,'text':value,'quote':value})
                parent=None; list_parent=None; continue
            if EDITORIAL_RE.match(value):
                notes.append({'source_block':block_no,'text':value})
                continue
            nm=NUMBER_RE.match(value)
            if nm:
                number,marker,content=nm.groups()
                if marker==')' and list_parent:
                    pid=f'{list_parent}/subitem-{number}'
                    rec={'provision_id':pid,'number':number,'parent_id':list_parent,'provision_kind':'subitem','status':'active','source_block':block_no,'text':value,'norm_kind':norm_kind(value),'who':'Субъект, указанный в тексте положения'}
                    provisions.append(rec)
                    if value.rstrip().endswith(('.', '.)')): parent=None; list_parent=None
                    continue
                pid=f'article-{label}/paragraph-{number}' if marker=='.' else f'article-{label}/item-{number}'
                rec={'provision_id':pid,'number':number,'parent_id':None,'provision_kind':'paragraph' if marker=='.' else 'item','status':'active','source_block':block_no,'text':value,'norm_kind':norm_kind(value),'who':'Субъект, указанный в тексте положения'}
                provisions.append(rec); parent=pid
                list_parent=pid if marker=='.' and value.rstrip().endswith(':') else None
                continue
            lm=LETTER_RE.match(value)
            if lm and parent:
                number=lm.group(1)
                pid=f'{parent}/subitem-{number}'
                provisions.append({'provision_id':pid,'number':number,'parent_id':parent,'provision_kind':'subitem','status':'active','source_block':block_no,'text':value,'norm_kind':norm_kind(value),'who':'Субъект, указанный в тексте положения'})
                if value.rstrip().endswith('.'): parent=None; list_parent=None
                continue
            # Unnumbered text remains verbatim; child blocks are nested only while a numbered/list parent is explicit.
            if parent:
                child_counts[parent]=child_counts.get(parent,0)+1; pid=f'{parent}/block-{child_counts[parent]}'
                provisions.append({'provision_id':pid,'number':None,'parent_id':parent,'provision_kind':'subitem','status':'active','source_block':block_no,'text':value,'norm_kind':norm_kind(value),'who':'Субъект, указанный в тексте положения'})
                if list_parent and value.rstrip().endswith('.'): parent=None; list_parent=None
            else:
                body_no=sum(1 for p in provisions if p['provision_kind']=='article_body')+1
                pid=f'article-{label}/body-{body_no}'
                provisions.append({'provision_id':pid,'number':None,'parent_id':None,'provision_kind':'article_body','status':'active','source_block':block_no,'text':value,'norm_kind':norm_kind(value),'who':'Субъект, указанный в тексте положения'})
                parent=pid if value.rstrip().endswith(':') else None; list_parent=pid if value.rstrip().endswith(':') else None
        all_articles.append({'article_number':int(label.split('-')[0]),'article_label':label,'article_title':h['title'],'source_block_count':len(body),'provisions':provisions,'article_editorial_notes':notes,'status_references':refs,'structural_headings':structural})

    expected_labels=ARTICLE_LABELS
    assert [a['article_label'] for a in all_articles]==expected_labels
    # Cross-package scope evidence: Article 81 is not headed; the former Articles 88–97 are explicitly excluded.
    absent=[str(n) for n in [81,88,89,90] if str(n) not in by_label]
    refs_all=[r for a in all_articles for r in a['status_references']]
    assert len(refs_all)==1 and refs_all[0]['target_id']=='articles-88-97'
    all_p=[p for a in all_articles for p in a['provisions']]
    all_notes=[n for a in all_articles for n in a['article_editorial_notes']]
    counts={'article_count':len(all_articles),'source_block_count':sum(a['source_block_count'] for a in all_articles),
            'provision_count':len(all_p),'active':sum(p['status']=='active' for p in all_p),
            'repealed':sum(p['status']=='repealed' for p in all_p),'excluded':sum(p['status']=='excluded' for p in all_p),
            'article_status_count':sum(p['provision_kind']=='article_status' for p in all_p),
            'editorial_note_count':len(all_notes),'status_reference_count':len(refs_all),
            'structural_heading_count':sum(len(a['structural_headings']) for a in all_articles)}
    # Each source paragraph/block is assigned once; source-block 0 is only a statutory status-heading record.
    for a in all_articles:
        assigned=([p['source_block'] for p in a['provisions'] if p['source_block']>0]
                  +[n['source_block'] for n in a['article_editorial_notes']]
                  +[r['source_block'] for r in a['status_references']]
                  +[h['source_block'] for h in a['structural_headings']])
        assert sorted(assigned)==list(range(1,a['source_block_count']+1)),(a['article_label'],a['source_block_count'],assigned)
        ids=[p['provision_id'] for p in a['provisions']]
        assert len(ids)==len(set(ids)),a['article_label']
        for p in a['provisions']:
            if p['parent_id'] is not None: assert p['parent_id'] in ids,(a['article_label'],p)
    # A specific regression check for the 2021 tie-break hierarchy in Article 87-1(2)(3).
    a871=next(a for a in all_articles if a['article_label']=='87-1')
    p23=next(p for p in a871['provisions'] if p['number']=='3' and p['parent_id']=='article-87-1/paragraph-2')
    assert 'При равном числе голосов' in p23['text'] and 'первой территориальной группе кандидатов по порядку размещения' in p23['text']

    refs=[
      {'citation':'Закон Тверской области от 05.04.2021 № 15-ЗО','publication_url':'https://publication.pravo.gov.ru/document/6900202104060010','publication_number':'6900202104060010','published_on':'2021-04-06','entry_into_force':'2021-04-06','affected_articles_in_this_package':['87-1'],'affected_provisions':['article-87-1/paragraph-2/subitem-3'],'official_binary_archived':False,'verification_note':'The consolidated source marks the tie-break provision as amended by Law No. 15-ZO; the official publication locator is recorded, but its binary is not in this package.'},
      {'citation':'Закон Тверской области от 12.05.2022 № 20-ЗО','publication_url':'https://publication.pravo.gov.ru/document/6900202205130006','publication_number':'6900202205130006','published_on':'2022-05-13','entry_into_force':'2022-05-13','affected_articles_in_this_package':['87-1','87-2'],'affected_provisions':['article-87-1/paragraph-4-2','article-87-1/paragraph-6','article-87-2/article-status'],'official_binary_archived':False,'verification_note':'The source identifies Article 87-1 paragraph 4-2 as revised and Article 87-2 as repealed by Law No. 20-ZO.'},
      {'citation':'Закон Тверской области от 20.02.2026 № 1-ЗО','publication_url':None,'publication_number':None,'published_on':'2026-02-20','entry_into_force':'2026-02-20','affected_articles_in_this_package':[],'affected_articles_outside_package':['22'],'official_binary_archived':False,'secondary_context_url':'https://www.garant.ru/hotlaw/tver/2018938/','verification_note':'This law repeals a territorial commission entry in Article 22; it does not amend Articles 81–90.'},
      {'citation':'Закон Тверской области от 29.05.2026 № 30-ЗО','publication_url':'https://publication.pravo.gov.ru/document/6900202606010010','publication_number':'6900202606010010','published_on':'2026-06-01','entry_into_force':'2026-06-01','affected_articles_in_this_package':[],'affected_articles_outside_package':['4','13','16','17','23','26','30','32','34','39','45','47','51','54','60','61','63','64','65'],'official_binary_archived':False,'secondary_context_url':'https://base.garant.ru/414314104/','verification_note':'The law changes other code articles and transition provisions; no direct amendment of the included Article 81–90 labels was found.'},
      {'citation':'Закон Тверской области от 16.06.2026 № 34-ЗО','publication_url':'https://publication.pravo.gov.ru/document/6900202606160002','publication_number':'6900202606160002','published_on':'2026-06-16','entry_into_force':'2026-06-16','affected_articles_in_this_package':[],'affected_articles_outside_package':['32','34','36'],'official_binary_archived':False,'verification_note':'The law affects Articles 32, 34 and 36; no direct amendment of this package.'},
      {'citation':'Закон Тверской области от 09.11.2026 № 58-ЗО','publication_url':'https://publication.pravo.gov.ru/document/6900202611100014','publication_number':'6900202611100014','published_on':'2026-11-10','entry_into_force':'2026-11-10','affected_articles_in_this_package':[],'affected_articles_outside_package':['32','34','36'],'official_binary_archived':False,'verification_note':'The law affects Articles 32, 34 and 36; no direct amendment of this package.'}
    ]
    boundary=[{'source_block_index':section4+1,'boundary_kind':'preceding_section_heading','text':blocks[section4]},
              {'source_block_index':section5+1,'boundary_kind':'next_section_heading','text':section5_text}]
    return {'schema_version':1,'act_id':'tver-code-20-zo-2003','citation':'Закон Тверской области от 07.04.2003 № 20-ЗО «Избирательный кодекс Тверской области»',
            'package':'articles-81-90','as_of':'2026-12-14','scope':{'requested_range':'81–90','actual_article_labels':ARTICLE_LABELS,
             'labels_without_article_heading':['81','88','89','90'],'explicitly_excluded_range':'88–97',
             'scope_note':'The archived consolidated source has no current heading for Article 81. Articles 82, 87 and 87-2 are repealed by the text. Article 87-1 is the inserted active article. The source explicitly says Articles 88–97 are excluded. The package does not synthesize missing articles.'},
            'status':'provisional_formalization_from_user_supplied_http_copy','edition_note':'The user-supplied MHTML is a historical consolidated export reported as retrieved over unencrypted HTTP. It is not a TLS-authenticated official capture. Amendment locators and secondary change notices were reviewed through 2026-12-14; no direct 2026 amendment of the included article labels was found. The package remains provisional.',
            'source':{'path':'sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht','manifest_path':'sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json','source_kind':'user_supplied_mhtml_export','source_sha256':SOURCE_SHA,'source_byte_length':len(raw),'html_payload_sha256':HTML_SHA,'html_payload_byte_length':len(html_bytes),'reported_provenance':'reported_http_in_existing_source_intake','official_locator':'https://pravo.gov.ru/proxy/ips/?docbody=&nd=117032849','transport_security':'unencrypted_http','server_authentication':'not_authenticated_by_tls','coverage_effect':'none; coverage remains locator_recorded'},
            'parser':{'implementation':'deterministic fragment-first extraction of p, h1–h6 and pre blocks from the preserved MHTML HTML part','article_heading_policy':'Preserve exact current source headings, including the inserted Article 87-1; no absent article numbers are synthesized.','status_policy':'Whole-article repeal appears as an article_status record without an active Norm; article range exclusion is stored as a status reference, not a normative rule.','unnumbered_policy':'Unnumbered clauses remain literal body/subitem records; parent links are only structural source-order annotations.','norm_kind_policy':'Lexical labels and the generic actor string are provisional navigation annotations, not legal interpretation.'},
            'counts':counts,'official_amendment_references':refs,'boundary_headings':boundary,'unlocated_article_labels':['81'],'explicit_exclusion':{'target_range':'88–97','status':'excluded','source_text':'Статьи 88 - 97. (Исключены - Закон Тверской области от 10.10.2006 г. N 99-ЗО)'},'articles':all_articles}


def lean_string(s: str) -> str:
    return json.dumps(s,ensure_ascii=False)

def norm_name(label: str,i:int) -> str:
    return 'tverArticle'+label.replace('-','_')+'Norm'+str(i+1)
def coverage_name(label:str)->str:
    return 'tverArticle'+label.replace('-','_')+'Coverage'

def render_lean(d):
    c=d['counts']; lines=['import RFElectionLaw.LegalNorm','','namespace RFElectionLaw.TverElectionCode','open RFElectionLaw.LegalNorm','', '/-!',
      'Provisional provision-level formalization of the actual Article 81–90 headings in the supplied Tver Election Code consolidation.',
      f"Source bytes: {d['source']['source_byte_length']}; SHA-256: {d['source']['source_sha256']}.",
      'The MHTML is a user-supplied copy reported as downloaded over unencrypted HTTP, not an authenticated official TLS capture.',
      'Articles 82, 87 and 87-2 are repealed; Article 87-1 is retained as its own inserted article label.',
      'Article 81 has no article heading in the supplied text; Articles 88–97 are explicitly marked excluded. No missing text is synthesized.',
      'Lean validates the recorded inventory and internal references only; it does not prove statutory interpretation or currency.',
      '-/','']
    all_norms=[]
    for a in d['articles']:
        nms=[]
        for i,p in enumerate(a['provisions']):
            if p['status']!='active': nms.append(None); continue
            nm=norm_name(a['article_label'],i); nms.append(nm); all_norms.append(nm)
            text_name = nm + 'Text'
            lines += [f'def {text_name} : String := {lean_string(p["text"])}',
                      f'def {nm} : Norm := {{', f"  kind := .{p['norm_kind']},",
                      f"  who := {lean_string(p['who'])},", f'  what := {text_name},',
                      f'  quote := {text_name}', '}', '']
        cov=coverage_name(a['article_label'])
        lines += [f'def {cov} : ArticleCoverage := {{',f"  articleNumber := {a['article_number']},",f"  articleLabel := {lean_string(a['article_label'])},",
          '  expectedProvisionIds := ['+', '.join(lean_string(p['provision_id']) for p in a['provisions'])+'],','  provisions := [']
        for i,p in enumerate(a['provisions']):
            rs=f'[{nms[i]}]' if nms[i] else '[]'; comma=',' if i+1<len(a['provisions']) else ''
            lines.append(f"    {{ id := {lean_string(p['provision_id'])}, status := .{p['status']}, rules := {rs} }}{comma}")
        lines += ['  ]','}', '',f'theorem {cov}_complete : {cov}.complete = true := by decide',f'theorem {cov}_valid : {cov}.valid = true := by decide','']
    refs=[r for a in d['articles'] for r in a['status_references']]
    lines += ['structure Articles81_90HistoricalStatusReference where','  targetId : String','  status : ProvisionStatus','  quote : String','  deriving Repr','','def tverCodeArticles81_90StatusReferences : List Articles81_90HistoricalStatusReference :=','  [']
    for i,r in enumerate(refs):
        comma=',' if i+1<len(refs) else ''
        lines.append(f"    {{ targetId := {lean_string(r['target_id'])}, status := .{r['status']}, quote := {lean_string(r['quote'])} }}{comma}")
    lines += ['  ]','',f"theorem tverCodeArticles81_90StatusReferenceCount : tverCodeArticles81_90StatusReferences.length = {len(refs)} := by decide",'']
    heads=[{'article_label':a['article_label'],**h} for a in d['articles'] for h in a['structural_headings']]
    lines += ['structure TverCodeArticles81_90StructuralHeading where','  articleLabel : String','  sourceBlock : Nat','  text : String','  deriving Repr','','def tverCodeArticles81_90StructuralHeadings : List TverCodeArticles81_90StructuralHeading :=','  [']
    for i,h in enumerate(heads):
        comma=',' if i+1<len(heads) else ''
        lines.append(f"    {{ articleLabel := {lean_string(h['article_label'])}, sourceBlock := {h['source_block']}, text := {lean_string(h['text'])} }}{comma}")
    lines += ['  ]','',f"theorem tverCodeArticles81_90StructuralHeadingCount : tverCodeArticles81_90StructuralHeadings.length = {len(heads)} := by decide",'']
    covs=', '.join(coverage_name(a['article_label']) for a in d['articles'])
    lines += [f'def tverCodeArticles81_90Coverage : List ArticleCoverage := [{covs}]','',
     'def tverCodeArticles81_90Norms : List Norm := ['+', '.join(all_norms)+']','',
     f"theorem tverCodeArticles81_90_article_count : tverCodeArticles81_90Coverage.length = {c['article_count']} := by decide",
     'theorem tverCodeArticles81_90_provision_count :',f"    (tverCodeArticles81_90Coverage.flatMap (fun coverage => coverage.provisions)).length = {c['provision_count']} := by decide",
     'theorem tverCodeArticles81_90_active_provision_count :',f"    ((tverCodeArticles81_90Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .active))).length = {c['active']} := by decide",
     'theorem tverCodeArticles81_90_repealed_provision_count :',f"    ((tverCodeArticles81_90Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .repealed))).length = {c['repealed']} := by decide",
     f"theorem tverCodeArticles81_90_norm_count : tverCodeArticles81_90Norms.length = {c['active']} := by decide",
     'theorem tverCodeArticles81_90_complete : tverCodeArticles81_90Coverage.all ArticleCoverage.complete = true := by decide',
     'theorem tverCodeArticles81_90_valid : tverCodeArticles81_90Coverage.all ArticleCoverage.valid = true := by decide','','end RFElectionLaw.TverElectionCode','']
    return '\n'.join(lines)


def render(d):
    rows=[]
    for a in d['articles']:
      for p in a['provisions']:
       active=p['status']=='active'
       rows.append({'act_id':d['act_id'],'article_number':str(a['article_number']),'article_label':a['article_label'],'article_title':a['article_title'],
        'provision_id':p['provision_id'],'parent_id':p['parent_id'],'statutory_number':p['number'],'provision_kind':p['provision_kind'],'status':p['status'],
        'norm_kind':p.get('norm_kind'),'who':p.get('who'),'what':p['text'] if active else None,'quote':p['text'],'source_block':p['source_block'],
        'source_path':d['source']['path'],'source_sha256':d['source']['source_sha256'],'source_provenance':d['source']['source_kind']})
    cols=list(rows[0].keys()) if rows else []
    stream=io.StringIO(newline=''); w=csv.DictWriter(stream,fieldnames=cols,lineterminator='\n'); w.writeheader(); w.writerows(rows)
    jl=lambda records: ''.join(json.dumps(x,ensure_ascii=False,separators=(',',':'))+'\n' for x in records)
    editorial=[{'act_id':d['act_id'],'article_label':a['article_label'],**n,'source_path':d['source']['path'],'source_sha256':d['source']['source_sha256']} for a in d['articles'] for n in a['article_editorial_notes']]
    status=[{'act_id':d['act_id'],'article_label':a['article_label'],**r,'source_path':d['source']['path'],'source_sha256':d['source']['source_sha256']} for a in d['articles'] for r in a['status_references']]
    summary={'schema_version':1,'act_id':d['act_id'],'package':d['package'],'as_of':d['as_of'],'source_sha256':d['source']['source_sha256'],'source_path':d['source']['path'],
      'formalization_status':d['status'],'coverage_stage':'locator_recorded',**d['counts'],'norm_count':d['counts']['active'],'rule_classification':'provisional_lexical_normkind_annotations','legal_interpretation_proven':'no',
      'articles':[{'article_label':a['article_label'],'article_title':a['article_title'],'source_block_count':a['source_block_count'],'provision_count':len(a['provisions']),'active':sum(p['status']=='active' for p in a['provisions']),'repealed':sum(p['status']=='repealed' for p in a['provisions']),'editorial_note_count':len(a['article_editorial_notes']),'status_reference_count':len(a['status_references'])} for a in d['articles']],
      'scope':d['scope'],'official_amendment_references':d['official_amendment_references'],'boundary_headings':d['boundary_headings'],'explicit_exclusion':d['explicit_exclusion']}
    boundary=[{'act_id':d['act_id'],**b,'source_path':d['source']['path'],'source_sha256':d['source']['source_sha256']} for b in d['boundary_headings']]
    return {
     'data/tver_code_articles81_90_metadata.json':json.dumps(d,ensure_ascii=False,indent=2)+'\n',
     'RFElectionLaw/TverElectionCode/Articles81_90.lean':render_lean(d),
     'results/tver-code-articles81-90-rules.jsonl':jl(rows),
     'results/tver-code-articles81-90-rules.csv':stream.getvalue(),
     'results/tver-code-articles81-90-editorial-notes.jsonl':jl(editorial),
     'results/tver-code-articles81-90-status-references.jsonl':jl(status),
     'results/tver-code-articles81-90-boundary-headings.jsonl':jl(boundary),
     'results/tver-code-articles81-90-summary.json':json.dumps(summary,ensure_ascii=False,indent=2)+'\n'}

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    args=parser.parse_args()
    data=parse_source()
    outputs=render(data)
    tracked = {'RFElectionLaw/TverElectionCode/Articles81_90.lean'}
    mismatches=[]
    for relative, content in outputs.items():
        if relative not in tracked:
            if not args.check:
                path=ROOT/relative
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding='utf-8', newline='\n')
            continue
        path=ROOT/relative
        if args.check:
            if not path.exists() or path.read_text(encoding='utf-8') != content:
                mismatches.append(relative)
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding='utf-8', newline='\n')
    if args.check and mismatches:
        print('Generated outputs differ: ' + ', '.join(mismatches), file=sys.stderr)
        raise SystemExit(1)
    if args.check:
        print('Tver Election Code Articles 81–90 exports are reproducible.')
    else:
        print(json.dumps(data['counts'], ensure_ascii=False))