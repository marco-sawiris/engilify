#!/usr/bin/env python3
"""Parse St-Takla bilingual liturgy/psalmody pages: keep the Arabic column only.

The Coptic column on these pages is legacy-font encoded (CS Avva Shenouda),
not Unicode, so it is not imported. Entry order follows the group index page.
Usage: parse_liturgy.py <raw_dir> <crawl.json> <out.json> <group-spec.json>
"""
import hashlib, json, re, sys, urllib.parse
from bs4 import BeautifulSoup

def page(raw_dir, url):
    fn = f"{raw_dir}/{hashlib.md5(url.encode()).hexdigest()}.html"
    return open(fn, 'rb').read().decode('cp1256', errors='ignore')

def norm(s):
    s = s.replace('\xa0', ' ')
    return re.sub(r'\s+', ' ', s).strip()

def cell_text(td):
    for br in td.find_all('br'):
        br.replace_with('\n')
    lines = [norm(l) for l in td.get_text().split('\n')]
    lines = [l for l in lines if l]
    out = []
    for l in lines:
        if out and out[-1].endswith(':') and len(out[-1]) < 20:
            out[-1] = out[-1] + ' ' + l
        else:
            out.append(l)
    return out

def parse_page(html):
    soup = BeautifulSoup(html, 'html.parser')
    h1 = soup.find('h1')
    parts = []
    if h1:
        parts = [norm(a.get_text(' ')) for a in h1.find_all('a')] or [norm(h1.get_text(' '))]
        parts = [p for p in parts if p]
    paras = []
    for td in soup.find_all('td', class_='arabictext'):
        for l in cell_text(td):
            paras.append(l)
    if not paras:
        paras = fallback(soup, h1)
    return parts, paras

STOP = ('تقصير الرابط', 'الخولاجي', 'الإبصلمودية', 'الابصلمودية')

def fallback(soup, h1):
    """Arabic-only pages (no language columns): take plain paragraphs after the title."""
    out, started = [], h1 is None
    for el in soup.find_all(['h1', 'p', 'td']):
        if el is h1:
            started = True; continue
        if not started or el.find(['p', 'td', 'table', 'div']):
            continue
        t = norm(el.get_text(' '))
        if not t or not re.search(r'[\u0600-\u06ff]', t):
            continue
        a = el.find('a')
        if a and norm(a.get_text(' ')) == t:
            continue  # prev/next/breadcrumb links
        if t.startswith(STOP[0]) or t in STOP[1:]:
            break
        out.append(t)
    n = len(out)
    if n >= 2 and n % 2 == 0 and out[:n // 2] == out[n // 2:]:
        out = out[:n // 2]
    return out

def index_order(html, base, known):
    seen, order = set(), []
    for h in re.findall(r'href="([^"#]+)"', html):
        u = urllib.parse.urljoin(base, h)
        if u in known and u not in seen:
            seen.add(u); order.append(u)
    return order

def main():
    raw, crawl, out, spec = sys.argv[1:5]
    known = set(json.load(open(crawl, encoding='utf-8')))
    spec = json.load(open(spec, encoding='utf-8'))
    entries, unresolved, used = [], [], set()
    for ent in spec['entries']:
        base = ent['index']
        order = [u for u in index_order(page(raw, base), base, known)
                 if u.startswith(ent['prefix']) and u != base]
        secs = []
        for u in order:
            if u in used and not ent.get('allow_reuse'):
                continue
            parts, paras = parse_page(page(raw, u))
            if not paras:
                unresolved.append(u); continue
            used.add(u)
            title = parts[-1] if parts else u.rsplit('/', 1)[-1]
            title = re.sub(r'^\d+\s*[\u0028\u0029\-\.]*\s*', '', title) or title
            secs.append({'t': title, 'p': paras, 'u': u})
        entries.append({'id': ent['id'], 'module': ent['module'], 'category': ent['category'],
                        'title': ent['title'], 'subtitle': ent.get('subtitle', ''), 'index': base, 'sections': secs})
    json.dump({'entries': entries, 'unresolved': unresolved}, open(out, 'w', encoding='utf-8'), ensure_ascii=False)
    for e in entries:
        print(e['id'], len(e['sections']), 'sections', sum(len(s['p']) for s in e['sections']), 'paragraphs')
    print('unresolved', len(unresolved))

if __name__ == '__main__':
    main()
