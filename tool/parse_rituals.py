#!/usr/bin/env python3
"""Add laqan (apostles' feast), qandil (unction of the sick) and the deacon's-service
responses (Khedmet-El-Shammas Maradat) to assets/local_content/khulagy.json.

Usage: parse_rituals.py <raw_dir> <lit_dir> <khulagy.json>   (idempotent)
"""
import json, re, sys
sys.path.insert(0, '/tmp/eng-implementation/tool')
from parse_liturgy import page, parse_page

SKIP = re.compile(r'^(أيام شهر|الصفحة الرئيسية|العودة|إذهب إلى|^\|)')


def clean_paras(paras):
    return [p.strip() for p in paras if p.strip() and not SKIP.match(p.strip())]


def secs_from_pages(raw, urls, title_from_parts=True):
    secs, missing = [], []
    for u in urls:
        parts, paras = parse_page(page(raw, u))
        paras = clean_paras(paras)
        if not paras:
            missing.append(u); continue
        title = None
        for p in parts:
            p = p.strip()
            if p and 'St-Takla' not in p and len(p) < 120:
                title = p
        if not title:
            title = paras[0][:100] if len(paras[0]) < 120 else paras[0][:60]
        secs.append({'t': title, 'p': paras})
    return secs, missing


def main():
    raw, lit, out = sys.argv[1:4]
    data = json.load(open(out, encoding='utf-8'))
    ent = {k: v for k, v in data['entries'].items() if k not in ('kh-laqan', 'kh-qandil', 'kh-maradat')}

    laqan = json.load(open(f'{lit}/laqan.json', encoding='utf-8'))
    urls = [u for u in laqan if u.endswith('.html') and '/apostles-feast/' in u
            and 'index' not in u]
    secs, miss1 = secs_from_pages(raw, urls)
    ent['kh-laqan'] = {'title': 'صلاة لقان عيد الرسل', 'category': 'prayers', 'sections': secs}

    qandil = json.load(open(f'{lit}/qandil.json', encoding='utf-8'))
    urls = [u for u in qandil if u.endswith('.html') and 'index' not in u]
    def qkey(u):
        f = u.rsplit('/', 1)[-1]
        m = re.match(r'(\d+)-', f)
        return (int(m.group(1)) if m else 99, f)
    urls.sort(key=qkey)
    secs2, miss2 = secs_from_pages(raw, urls)
    ent['kh-qandil'] = {'title': 'صلاة القنديل (سر مسحة المرضى)', 'category': 'prayers', 'sections': secs2}

    deacons = json.load(open(f'{lit}/deacons.json', encoding='utf-8'))
    urls = [u for u, v in deacons.items() if v and '/Maradat-' in u]
    urls.sort(key=lambda u: int(re.search(r'Maradat-(\d+)', u).group(1)))
    secs3, miss3 = secs_from_pages(raw, urls)
    ent['kh-maradat'] = {'title': 'مردات خدمة الشماس', 'category': 'maradat', 'sections': secs3}

    data['entries'] = ent
    json.dump(data, open(out, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    for name, s, m in (('kh-laqan', secs, miss1), ('kh-qandil', secs2, miss2), ('kh-maradat', secs3, miss3)):
        print(name, len(s), 'sections', sum(len(x['p']) for x in s), 'paragraphs; missing', len(m), m[:3])


if __name__ == '__main__':
    main()
