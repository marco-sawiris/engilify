#!/usr/bin/env python3
"""Add the St-Takla Dallal Shahr Kiahk (Kiahk-Praises-*) to assets/local_content/psalmody.json.

One entry per St-Takla index page 01..12 (each page lists its hymns in order). Section
order and titles come from the index pages' own links. Arabic column only.
Usage: parse_dallal.py <raw_dir> <crawl.json> <psalmody.json>   (idempotent, ids ps-19..)
"""
import json, re, sys, urllib.parse
from parse_liturgy import page, parse_page, index_order


def clean(t):
    t = re.sub(r'\s+', ' ', t).strip()
    return re.sub(r'^\d+\s*[\(\-\)\.]*\s*', '', t)


def main():
    raw, crawl, out = sys.argv[1:4]
    known = set(json.load(open(crawl, encoding='utf-8')))
    data = json.load(open(out, encoding='utf-8'))
    # keep ps-01..ps-18, drop any prior dallal run (ps-19..ps-30)
    ent = {k: v for k, v in data['entries'].items() if not re.match(r'ps-(19|2\d|30)$', k)}
    idxs = sorted(u for u in known if re.search(r'index-(0[1-9]|1[0-2])\.html$', u))
    seen = set()
    n = 19
    report = []
    unresolved = []
    for iu in idxs:
        html = page(raw, iu)
        titles = {}
        for m in re.finditer(r'<a[^>]+href="([^"#]+)"[^>]*>(.*?)</a>', html, flags=re.S):
            u = urllib.parse.urljoin(iu, m.group(1))
            t = clean(re.sub('<[^>]+>', ' ', m.group(2)))
            if u in known and u not in titles and t:
                titles[u] = t
        secs = []
        for u in index_order(html, iu, known):
            if 'index' in u.rsplit('/', 1)[-1] or u in seen:
                continue
            parts, paras = parse_page(page(raw, u))
            if not paras:
                unresolved.append(u); continue
            seen.add(u)
            title = titles.get(u) or clean(parts[-1] if parts else u.rsplit('/', 1)[-1])
            secs.append({'t': title, 'p': paras})
        if not secs:
            continue
        ent['ps-%02d' % n] = {'title': 'دلال شهر كيهك %d' % (n - 18), 'category': 'دلال شهر كيهك', 'sections': secs}
        report.append(('ps-%02d' % n, len(secs), sum(len(s['p']) for s in secs)))
        n += 1
    data['entries'] = ent
    json.dump(data, open(out, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    for r in report: print(*r)
    print('total', sum(r[1] for r in report), 'hymns', sum(r[2] for r in report), 'paragraphs; unresolved', len(unresolved), unresolved[:5])


if __name__ == '__main__':
    main()
