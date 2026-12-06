#!/usr/bin/env python3
"""Add the St-Takla Difnar (001-Dafnar, per-Coptic-day antiphonarium) to psalmody.json.

One entry per Coptic month (13), sections = days of the month. Arabic text only.
Usage: parse_defnar.py <raw_dir> <crawl.json> <psalmody.json>   (idempotent, ids ps-31..ps-43)
"""
import json, re, sys
from parse_liturgy import page, parse_page

MONTHS = [('01-Toot', 'توت'), ('02-Babah', 'بابة'), ('03-Hatoor', 'هاتور'),
          ('04-Keyahk', 'كيهك'), ('05-Topah', 'طوبة'), ('06-Amsheer', 'أمشير'),
          ('07-Baramhat', 'برمهات'), ('08-Bermodah', 'برمودة'), ('09-Bashans', 'بشنس'),
          ('10-Bawoonah', 'بؤونة'), ('11-Abeeb', 'أبيب'), ('12-Mesraa', 'مسرى'),
          ('13-Nasea', 'النسيء')]
BASE = 'https://st-takla.org/Full-Free-Coptic-Books/FreeCopticBooks-016-Church-Books/001-Dafnar/'
NAV = re.compile(r'^(أيام شهر|^\d+\s*\|)')


def clean_paras(paras):
    out = []
    for p in paras:
        t = p.strip()
        if not t or NAV.match(t):
            continue
        out.append(t)
    return out


def main():
    raw, crawl, out = sys.argv[1:4]
    known = set(json.load(open(crawl, encoding='utf-8')))
    data = json.load(open(out, encoding='utf-8'))
    ent = {k: v for k, v in data['entries'].items() if not re.match(r'ps-(3[1-9]|4[0-3])$', k)}
    n = 31
    report = []
    missing = []
    for slug, name in MONTHS:
        secs = []
        day_urls = sorted((u for u in known if f'/{slug}/' in u),
                          key=lambda u: int(re.search(r'/(\d+)-[^/]+\.html$', u).group(1)))
        for u in day_urls:
            parts, paras = parse_page(page(raw, u))
            paras = clean_paras(paras)
            if not paras:
                missing.append(u); continue
            daynum = re.search(r'/(\d+)-[^/]+\.html$', u).group(1)
            title = paras[0] if len(paras[0]) < 120 else f'اليوم {daynum} من شهر {name}'
            secs.append({'t': title, 'p': paras})
        if not secs:
            continue
        ent['ps-%02d' % n] = {'title': f'دفنار شهر {name}', 'category': 'الدفنار', 'sections': secs}
        report.append(('ps-%02d' % n, name, len(secs), sum(len(s['p']) for s in secs)))
        n += 1
    data['entries'] = ent
    json.dump(data, open(out, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    for r in report: print(*r)
    print('total', len(report), 'months', sum(r[2] for r in report), 'days',
          sum(r[3] for r in report), 'paragraphs; missing', len(missing), missing[:5])


if __name__ == '__main__':
    main()
