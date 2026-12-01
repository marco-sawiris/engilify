#!/usr/bin/env python3
"""Parse stored St-Takla commentary chapter pages into app JSON.

Input: text captured from the chapter pages of one Gospel index.
Output: {chapter: [{a: authorKey, v: sectionVerse, p: [paragraphs]}]}

No text is invented: paragraphs come from the page, images and dividers are dropped.
"""
import json
import re
import sys

AUTHOR = {'m': 'm', 'f': 'f'}


def parse(text, author_key):
    out = {}
    pages = [p for p in re.split(r'\n\[\d+\] ', text) if '# ' in p]
    for page in pages:
        head = re.search(r'#\s*[^\n]*?(\d+)\s*-\s*تفسير', page) or re.search(r'Chapter-(\d+)\.html', page)
        if not head:
            continue
        ch = int(head.group(1))
        body = page[head.end():]
        sections = []
        current = None
        for raw in body.split('\n'):
            line = raw.strip()
            if not line:
                continue
            if line.startswith('## '):
                title = line[3:].strip()
                num = re.match(r'^(\d+)\s*[.\-]', title)
                current = {'a': author_key, 'v': int(num.group(1)) if num else 0, 'p': []}
                sections.append(current)
                continue
            if line.startswith('![') or line.startswith('|') or line.startswith('---'):
                continue
            if current is None:
                continue
            if line.startswith('http'):
                continue
            current['p'].append(line)
        sections = [s for s in sections if s['p']]
        if sections:
            out[str(ch)] = sections
    return out


def main():
    src, out_path, author = sys.argv[1], sys.argv[2], sys.argv[3]
    data = parse(open(src, encoding='utf-8').read(), AUTHOR.get(author, author))
    payload = {
        'author': {'m': 'القمص تادرس يعقوب ملطي', 'f': 'القمص أنطونيوس فكري'}.get(author, author),
        'source': 'st-takla.org',
        'chapters': data,
    }
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, indent=1)
    total = sum(len(v) for v in data.values())
    paras = sum(len(s['p']) for v in data.values() for s in v)
    print(f'chapters={len(data)} sections={total} paragraphs={paras}')


if __name__ == '__main__':
    main()
