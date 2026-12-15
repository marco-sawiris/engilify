#!/usr/bin/env python3
"""Parse saved St-Takla commentary chapter HTML into app JSON.

Usage:
  parse_commentary_html.py <pages_dir> <gospel 01-04> <malaty|fekry> <out.json>

Pages are saved from st-takla.org chapter URLs as <author>-<gospel>-<chapter>.html.
Nothing is invented: paragraphs are the page's own text, split at its own section
headings. Site chrome (menus, index tables, image captions, cross-reference notes)
is dropped.
"""
import json
import os
import re
import sys

from bs4 import BeautifulSoup

AUTHORS = {
    'malaty': 'القمص تادرس يعقوب ملطي',
    'fekry': 'القمص أنطونيوس فكري',
}

SKIP_LINE = (
    re.compile(r'^St-Takla\.org Image'),
    re.compile(r'^صورة في موقع'),
    re.compile(r'^اضغط هنا لإظهار الفهرس'),
    re.compile(r'^اذهب مباشرةً'),
    re.compile(r'^يوجد أيضًا تفاسير'),
    re.compile(r'^الكتاب المقدس المسموع'),
    re.compile(r'^تأملات في كتاب'),
    re.compile(r'^\* ?تأملات'),
    re.compile(r'^←'),
    re.compile(r'^for smaller screens$'),
    re.compile(r'^شرح الكتاب المقدس'),
    re.compile(r'^الأجبية'),
    re.compile(r'^محتويات$'),
    re.compile(r'^Toggle navigation$'),
)

BLOCK = {'p', 'div', 'li', 'ul', 'ol', 'blockquote', 'tr', 'td', 'center', 'pre', 'table'}
HEADING = {'h1', 'h2', 'h3', 'h4', 'h5'}
# في صفحات الأجبية بعض عناوين المزامير مكتوبة <h1> مش <h3>. القاعدة دي بتخلي
# الـh1 يتقبل كعنوان قسم لما يكون بصيغة عنوان مزمور (مع أو من غير رقم).
PSALM_HEADING = re.compile(r'^\(?\s*\d*\s*\)?\s*المزمور\b')
DROP = {'img', 'script', 'style', 'form', 'input', 'iframe', 'noscript', 'svg', 'nav', 'header', 'footer'}
CHROME_CLASS = re.compile(r'navbar|visible-(xs|sm|md|lg)|bs-demo|collapse|breadcrumb|sidebar|menu|footer|header', re.I)


def clean(text):
    return re.sub(r'[ \t\r\n]+', ' ', text.replace('\u00a0', ' ')).strip()


def skipped(line):
    return any(p.match(line) for p in SKIP_LINE)


class Chapter:
    def __init__(self, br_breaks=False, psalm_h1=False):
        self.sections = []
        self.current = None
        self.buf = []
        self.br_breaks = br_breaks
        # صفحات الأجبية فيها عناوين مزامير <h1>؛ صفحات التفاسير لأ.
        self.psalm_h1 = psalm_h1

    def new_section(self, title):
        self.flush()
        title = clean(title)
        m = re.search(r'\((\d+)\s*[-–]', title) or re.search(r'\(\s*(\d+)\s*\)', title)
        self.current = {'v': int(m.group(1)) if m else 0, 't': title, 'p': []}
        self.sections.append(self.current)

    def flush(self):
        if self.buf:
            line = clean(' '.join(self.buf))
            self.buf = []
            if line and not skipped(line):
                if self.current is None:
                    # Text before the first heading still belongs to the chapter.
                    self.current = {'v': 0, 't': '', 'p': []}
                    self.sections.append(self.current)
                self.current['p'].append(line)

    def walk(self, node):
        for child in node.children:
            name = getattr(child, 'name', None)
            if name is None:
                text = clean(str(child))
                if text:
                    self.buf.append(text)
                continue
            if name == 'br' and self.br_breaks:
                self.flush()
                continue
            if name in DROP:
                continue
            if name == 'h1':
                # عنوان الأصحاح مش قسم؛ القسم الأول يبدأ بالعنوان اللي بعده.
                # لكن في الأجبية بعض عناوين المزامير مكتوبة <h1> (الغروب مزمور ٣،
                # و٢٢ مزمور في نصف الليل) — بنقبلها كعنوان قسم وإلا نص المزمور
                # بيلزق في آخر اللي قبله.
                if self.psalm_h1:
                    title = clean(child.get_text(' '))
                    if title and PSALM_HEADING.match(title) and not skipped(title):
                        self.new_section(title)
                continue
            if name in HEADING:
                title = clean(child.get_text(' '))
                # سطر زي "شرح الكتاب المقدس - العهد الجديد - القمص ..." مش عنوان قسم.
                if title and not skipped(title):
                    self.new_section(title)
                continue
            if name in BLOCK:
                self.flush()
                self.walk(child)
                self.flush()
                continue
            self.walk(child)

    def done(self):
        self.flush()
        out = []
        for s in self.sections:
            if not s['p']:
                continue
            item = {'v': s['v'], 'p': s['p']}
            if s['t']:
                item['t'] = s['t']
            out.append(item)
        return out


def strip_chrome(soup):
    for tag in soup.find_all(['nav', 'header', 'footer', 'script', 'style', 'form', 'noscript', 'iframe']):
        tag.decompose()
    for div in soup.find_all('div'):
        if div.decomposed:
            continue
        classes = ' '.join(div.get('class') or [])
        if classes and CHROME_CLASS.search(classes):
            div.decompose()
    for table in soup.find_all('table'):
        if table.decomposed:
            continue
        if 'اضغط هنا لإظهار الفهرس' in table.get_text():
            table.decompose()


def content_root(soup):
    """The smallest container around the chapter heading that holds the chapter body."""
    h1 = soup.find('h1')
    if h1 is None:
        return soup.find('div', class_='Section1') or soup.find('body') or soup
    node = h1.parent
    while node is not None and node.name not in ('body', 'html'):
        if len(node.get_text()) >= 3000:
            return node
        node = node.parent
    return soup.find('div', class_='Section1') or soup.find('body') or soup


def parse_page(path):
    raw = open(path, 'rb').read()
    try:
        html = raw.decode('cp1256')
    except UnicodeDecodeError:
        html = raw.decode('utf-8', errors='replace')
    soup = BeautifulSoup(html, 'html.parser')
    strip_chrome(soup)
    root = content_root(soup)
    ch = Chapter()
    ch.walk(root)
    return ch.done()


def main():
    pages_dir, gospel, author, out_path = sys.argv[1:5]
    chapters = {}
    for name in sorted(os.listdir(pages_dir)):
        m = re.match(rf'^{author}-{gospel}-(\d+)\.html$', name)
        if not m:
            continue
        sections = parse_page(os.path.join(pages_dir, name))
        if not sections:
            continue
        chapters[str(int(m.group(1)))] = [dict(a=author[0], **s) for s in sections]
    payload = {'author': AUTHORS[author], 'source': 'st-takla.org', 'chapters': chapters}
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, indent=1)
    total_sections = sum(len(v) for v in chapters.values())
    total_paras = sum(len(s['p']) for v in chapters.values() for s in v)
    print(f'{out_path}: chapters={len(chapters)} sections={total_sections} paragraphs={total_paras}')


if __name__ == '__main__':
    main()
