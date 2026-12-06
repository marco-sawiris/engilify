#!/usr/bin/env python3
"""Parse the St-Takla annual psalmody (Epsalmodia) index into category entries.

Each hymn page becomes one section inside its category; section order and titles
come from the real index page href order. Arabic column only (Coptic is
legacy-font encoded, not Unicode).
Usage: parse_psalmody.py <raw_dir> <crawl.json> <out.json> <index_url>
"""
import json, re, sys
from parse_liturgy import page, parse_page, index_order

# Category per hymn number, read off the index titles (each title names its group).
RANGES = [
    (1, 16, 'التسبحة السنوية'),
    (17, 42, 'ثيؤطوكية الأحد'),
    (43, 44, 'ختام الثيؤطوكيات والطلبات'),
    (45, 106, 'ثيؤطوكيات أيام الأسبوع'),
    (107, 114, 'ذكصولوجيات باكر'),
    (115, 149, 'أرباع الناقوس'),
    (150, 180, 'ذكصولوجيات واطس والقديسين'),
    (181, 219, 'ذكصولوجيات المناسبات والأعياد'),
    (221, 232, 'الإبصاليات الموسمية'),
]
CAT_ORDER = [c for _, _, c in RANGES]


def category(num):
    for lo, hi, cat in RANGES:
        if lo <= num <= hi:
            return cat
    return None


def clean(title):
    t = re.sub(r'\s+', ' ', title).strip()
    t = re.sub(r'^\d+\s*[\(\-\)\.]*\s*', '', t)
    return t


def main():
    raw, crawl, out, index = sys.argv[1:5]
    known = set(json.load(open(crawl, encoding='utf-8')))
    html = page(raw, index)
    order = index_order(html, index, known)
    import urllib.parse
    titles = {}
    for m in re.finditer(r'<a[^>]+href="([^"#]+)"[^>]*>(.*?)</a>', html, flags=re.S):
        u = urllib.parse.urljoin(index, m.group(1))
        t = clean(re.sub('<[^>]+>', ' ', m.group(2)))
        if u in known and u not in titles and t:
            titles[u] = t
    groups, unresolved = {}, []
    for u in order:
        if 'Praise-Epsalmodya-Tasbeha-' not in u:
            continue  # guide/navigation pages, not hymns
        m = re.search(r'Tasbeha-(\d{3})', u)
        cat = category(int(m.group(1))) if m else None
        if not cat:
            unresolved.append(u); continue
        parts, paras = parse_page(page(raw, u))
        if not paras:
            unresolved.append(u); continue
        title = titles.get(u) or clean(parts[-1] if parts else u.rsplit('/', 1)[-1])
        groups.setdefault(cat, []).append({'t': title, 'p': paras, 'u': u})
    entries = []
    for i, cat in enumerate(CAT_ORDER, 1):
        secs = groups.get(cat, [])
        if not secs:
            continue
        entries.append({'id': 'ps-%02d' % i, 'module': 'psalmody', 'category': cat,
                        'title': cat, 'subtitle': '%d لحنًا' % len(secs), 'index': index,
                        'sections': secs})
    json.dump({'entries': entries, 'unresolved': unresolved}, open(out, 'w', encoding='utf-8'), ensure_ascii=False)
    for e in entries:
        print(e['id'], e['category'], len(e['sections']), 'sections',
              sum(len(s['p']) for s in e['sections']), 'paragraphs')
    print('TOTAL', sum(len(e['sections']) for e in entries), 'sections',
          sum(len(s['p']) for e in entries for s in e['sections']), 'paragraphs')
    print('unresolved', len(unresolved), unresolved[:5])


if __name__ == '__main__':
    main()
