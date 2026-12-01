#!/usr/bin/env python3
"""Parse stored St-Takla daily pages (katameros + synaxarium) into app JSON.

Input: text captured from the st-takla reading-arabic / synaxarium-arabic views
(query parameters preserved exactly; only iday/imonth/iyear vary).
Output: JSON consumed by lib/content/daily_readings.dart.

This script never fabricates text: a day without verses stays without verses.
"""
import json
import re
import sys

MONTHS = {
    'يناير': 1, 'فبراير': 2, 'مارس': 3, 'أبريل': 4, 'مايو': 5, 'يونيو': 6,
    'يوليو': 7, 'أغسطس': 8, 'سبتمبر': 9, 'أكتوبر': 10, 'نوفمبر': 11, 'ديسمبر': 12,
}
SERVICES = ['العشية', 'باكر', 'قراءات القداس', 'القداس', 'القداس الإلهي', 'الساعة الثالثة', 'السادسة', 'التاسعة']
READING_TYPES = ('مزمور', 'إنجيل', 'البولس', 'الكاثوليكون', 'الكاثوليكون', 'الإبركسيس', 'ابركسيس', 'المزمور', 'الرسالة')


def parse_pages(text, requested=None):
    """Parse stored pages. When `requested` (ordered YYYY-MM-DD list) is given,
    each page is assigned the date that was requested for it, so Sunday pages
    (whose heading carries no Gregorian date) are not dropped."""
    days = {}
    pages = [p for p in re.split(r'\n\[\d+\] ', text) if 'قراءات' in p]
    for idx, page in enumerate(pages):
        head = re.search(r'قراءات\s+\S+,\s+(\d+)\s+(\S+)\s+(\d{4})\s+---\s+([^\n]+)', page)
        key = None
        coptic = ''
        if head:
            day, month_name, year, coptic = head.groups()
            month = MONTHS.get(month_name)
            if month:
                key = f'{year}-{month:02d}-{int(day):02d}'
            body = page[head.end():]
        else:
            # e.g. "قراءات الأول الأحد من Kiank - Abstinence"
            alt = re.search(r'قراءات\s+([^\n]+)', page)
            body = page[alt.end():] if alt else page
            if requested and idx < len(requested):
                key = requested[idx]
            coptic = (alt.group(1).strip() if alt else '')
        if not key:
            continue
        if not head and requested and idx < len(requested):
            key = requested[idx]
        synax = ''
        cut = body.find('\nالسنكسار')
        if cut >= 0:
            synax, body = body[cut:], body[:cut]

        services, current, reading = [], None, None
        for raw in body.split('\n'):
            line = raw.strip()
            if not line:
                continue
            if line in SERVICES:
                current = {'name': line, 'readings': []}
                services.append(current)
                reading = None
                continue
            if line.startswith(READING_TYPES) and current is not None:
                reading = {'type': line, 'ref': '', 'verses': []}
                current['readings'].append(reading)
                continue
            if reading is not None:
                if not reading['ref'] and re.match(r'^[\u0600-\u06FF\.\s]+\d+\s*:\s*[\d\s,\-–]+$', line):
                    reading['ref'] = line
                    continue
                verse = re.match(r'^\|\s*(\d+)\s*\|\s*(.+?)\s*\|$', line)
                if verse:
                    reading['verses'].append({'n': int(verse.group(1)), 't': verse.group(2).strip()})

        memorials = [l.strip() for l in synax.split('\n') if l.strip().startswith('تذكار')]
        days[key] = {
            'gregorian': key,
            'coptic': coptic.strip(),
            'services': services,
            'synaxariumMemorials': memorials,
            'synaxariumPresent': bool(synax.strip()),
            'source': 'st-takla.org reading-arabic (sm=3-8) + synaxarium-arabic (sm=3-7)',
        }
    return days


def main():
    src, out_path = sys.argv[1], sys.argv[2]
    requested = None
    if len(sys.argv) > 3:
        requested = [l.strip() for l in open(sys.argv[3], encoding='utf-8') if l.strip()]
    days = parse_pages(open(src, encoding='utf-8').read(), requested)
    payload = {
        'generatedFrom': 'st-takla daily pages',
        'license': 'unverified; owner instructed personal use with attribution; not for public distribution',
        'days': [days[k] for k in sorted(days)],
    }
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, indent=1)
    for k in sorted(days):
        d = days[k]
        verses = sum(len(r['verses']) for s in d['services'] for r in s['readings'])
        names = ','.join(s['name'] for s in d['services'])
        print(f"{k} {d['coptic']:<18} services={names or '-':<28} verses={verses:<4} memorials={len(d['synaxariumMemorials'])}")


if __name__ == '__main__':
    main()
