#!/usr/bin/env python3
"""Parse saved St-Takla Agpeya hour pages into app JSON.

Usage: parse_agpeya.py <pages_dir> <out.json>

Each page is one hour. Sections come from the page's own headings (المزمور
الخمسون، بدء الصلاة، المزامير، الإنجيل، القطع، التقديسات، التحليل ...) and the
paragraphs are the page's own text. Nothing is invented; menus, index tables and
image captions are dropped.
"""
import json
import os
import sys

from parse_commentary_html import Chapter, content_root, strip_chrome

from bs4 import BeautifulSoup

HOURS = {
    'Agbeya_01_Prime': ('prime', 'صلاة باكر'),
    'Agbeya_03_Terce': ('terce', 'صلاة الساعة الثالثة'),
    'Agbeya_06_Sext': ('sext', 'صلاة الساعة السادسة'),
    'Agbeya_09_None': ('none', 'صلاة الساعة التاسعة'),
    'Agbeya_11_Vespers': ('vespers', 'صلاة الغروب'),
    'Agbeya_12_Compline': ('compline', 'صلاة النوم'),
    'Agbeya_Viel': ('veil', 'صلاة الستار'),
    'Agbeya_Midnight': ('midnight', 'صلاة نصف الليل'),
}


def parse_page(path):
    raw = open(path, 'rb').read()
    try:
        html = raw.decode('cp1256')
    except UnicodeDecodeError:
        html = raw.decode('utf-8', errors='replace')
    soup = BeautifulSoup(html, 'html.parser')
    strip_chrome(soup)
    root = content_root(soup)
    ch = Chapter(br_breaks=True, psalm_h1=True)
    ch.walk(root)
    return ch.done()


def main():
    pages_dir, out_path = sys.argv[1:3]
    hours = {}
    for stem, (key, title) in HOURS.items():
        path = os.path.join(pages_dir, f'{stem}.html')
        if not os.path.exists(path):
            continue
        sections = parse_page(path)
        if not sections:
            continue
        # فهرس الصفحة بيطلع كأول قسم من غير عنوان: بنشيل منه سطور فهرس المحتويات.
        titles = {x.get('t', '') for x in sections if x.get('t')}
        first = sections[0]
        if not first.get('t'):
            first['p'] = [
                x for x in first['p']
                if x not in titles and x not in {':', '(إظهار/إخفاء)'} and len(x) >= 45
            ]
        sections = [x for x in sections if x['p']]
        hours[key] = {
            'title': title,
            'sections': [{'t': s.get('t', ''), 'p': s['p']} for s in sections],
        }
    payload = {'source': 'st-takla.org', 'hours': hours}
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, indent=1)
    for k, v in hours.items():
        print(f'{k}: sections={len(v["sections"])} paragraphs={sum(len(s["p"]) for s in v["sections"])}')


if __name__ == '__main__':
    main()
