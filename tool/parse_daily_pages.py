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
    # spelling variants seen on st-takla headings
    'يونية': 6, 'يولية': 7, 'اغسطس': 8,
}
SERVICES = ['العشية', 'باكر', 'قراءات القداس', 'القداس', 'القداس الإلهي', 'الساعة الثالثة', 'السادسة', 'التاسعة']
READING_TYPES = ('مزمور', 'إنجيل', 'البولس', 'الكاثوليكون', 'الكاثوليكون', 'الإبركسيس', 'ابركسيس', 'المزمور', 'الرسالة')


def parse_pages(text, requested=None):
    """Parse stored pages. When `requested` (ordered YYYY-MM-DD list) is given,
    each page is assigned the date that was requested for it, so Sunday pages
    (whose heading carries no Gregorian date) are not dropped."""
    days = {}
    unresolved = []
    mismatches = []
    pages = [p for p in re.split(r'\n\[\d+\] ', text) if 'view=reading-arabic' in p]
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
            if not month:
                # heading month spelling not recognized: fall through to URL key below
                head = None
        else:
            # e.g. "قراءات الأول الأحد من Kiank - Abstinence"
            alt = re.search(r'قراءات\s+([^\n]+)', page)
            body = page[alt.end():] if alt else page
            if requested and idx < len(requested):
                key = requested[idx]
            coptic = (alt.group(1).strip() if alt else '')
        requested_date = requested[idx] if requested and idx < len(requested) else None
        um = re.search(r'iday=(\d+)&imonth=(\d+)&iyear=(\d{4})', page[:400])
        url_key = f'{um.group(3)}-{int(um.group(2)):02d}-{int(um.group(1)):02d}' if um else None
        if not head:
            # Heading has no Gregorian date (e.g. a Sunday page): key it by the date in the
            # page's own request URL, which is the date that was fetched. No guessing.
            if not url_key:
                unresolved.append({'requestedDate': requested_date, 'heading': coptic,
                                   'reason': 'no Gregorian date in heading or URL'})
                continue
            key = url_key
        elif url_key and url_key != key:
            mismatches.append({'requestedDate': url_key, 'headingDate': key})
        if requested_date and requested_date != key:
            mismatches.append({'requestedDate': requested_date, 'headingDate': key})
        if not key:
            continue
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
            if line.startswith(READING_TYPES):
                # Infer the service from the reading line itself; on pages with
                # explicit service headers this matches the header, on pages
                # without them (some weekdays) it rebuilds the grouping.
                implicit = ('العشية' if 'العشية' in line else
                            'باكر' if 'باكر' in line else 'قراءات القداس')
                if current is None or current['name'] != implicit:
                    current = next((s for s in services if s['name'] == implicit), None)
                    if current is None:
                        current = {'name': implicit, 'readings': []}
                        services.append(current)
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

        # السنكسار: عناوين التذكار + النص الكامل اللي بعد كل عنوان
        syn_entries = []
        cur = None
        for raw in synax.split('\n'):
            t = raw.strip()
            if not t or t.startswith('|') or t.startswith('---'):
                continue
            if t.startswith('تذكار') or t.startswith('في مثل هذا اليوم') or t.startswith('استشهاد') or t.startswith('نياحة'):
                cur = {'title': t, 'body': []}
                syn_entries.append(cur)
                continue
            if cur is not None and len(t) > 40:
                cur['body'].append(t)
        memorials = [e['title'] for e in syn_entries]
        days[key] = {
            'gregorian': key,
            'coptic': coptic.strip(),
            'services': services,
            'synaxariumMemorials': memorials,
            'synaxariumEntries': [{'title': e['title'], 'body': ' '.join(e['body'])[:4000]} for e in syn_entries],
            'synaxariumPresent': bool(synax.strip()),
            'source': 'st-takla.org reading-arabic (sm=3-8) + synaxarium-arabic (sm=3-7)',
        }
    return days, unresolved, mismatches


def main():
    src, out_path = sys.argv[1], sys.argv[2]
    requested = None
    if len(sys.argv) > 3:
        requested = [l.strip() for l in open(sys.argv[3], encoding='utf-8') if l.strip()]
    days, unresolved, mismatches = parse_pages(open(src, encoding='utf-8').read(), requested)
    payload = {
        'generatedFrom': 'st-takla daily pages',
        'license': 'unverified; owner instructed personal use with attribution; not for public distribution',
        'days': [days[k] for k in sorted(days)],
        'unresolvedPages': unresolved,
        'dateMismatches': mismatches,
    }
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, indent=1)
    print(f"verified days={len(days)} unresolved={len(unresolved)} mismatches={len(mismatches)}")
    for k in sorted(days):
        d = days[k]
        verses = sum(len(r['verses']) for s in d['services'] for r in s['readings'])
        names = ','.join(s['name'] for s in d['services'])
        print(f"{k} {d['coptic']:<18} services={names or '-':<28} verses={verses:<4} memorials={len(d['synaxariumMemorials'])}")


if __name__ == '__main__':
    main()
