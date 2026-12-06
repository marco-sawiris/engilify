#!/usr/bin/env python3
"""Turn parsed St-Takla library JSON into the app's local_content asset shape.

Usage: emit_local_content.py <library_kh.json> <library_ps.json> <assets/local_content dir>
"""
import gzip, json, os, sys

def emit(lib, module, out_dir, name, module_override=None, category_override=None):
    data = json.load(open(lib, encoding='utf-8'))
    entries = {}
    for e in data['entries']:
        if module_override:
            e = dict(e, module=module_override)
        secs = [{'t': s['t'], 'p': s['p']} for s in e['sections'] if s['p']]
        entries[e['id']] = {'title': e['title'], 'category': category_override or e['category'],
                            'sections': secs}
    path = os.path.join(out_dir, name + '.json')
    raw = json.dumps({'entries': entries}, ensure_ascii=False, separators=(',', ':')).encode()
    open(path, 'wb').write(raw)
    with gzip.open(path + '.gz', 'wb', compresslevel=9) as f:
        f.write(raw)
    n = sum(len(v['sections']) for v in entries.values())
    p = sum(len(s['p']) for v in entries.values() for s in v['sections'])
    print(name, len(entries), 'entries', n, 'sections', p, 'paragraphs',
          len(raw) // 1024, 'KB raw', os.path.getsize(path + '.gz') // 1024, 'KB gz')

if __name__ == '__main__':
    kh, ps, out = sys.argv[1:4]
    emit(kh, 'khulagy', out, 'khulagy', module_override='khulagy', category_override=None)
    emit(ps, 'psalmody', out, 'psalmody')
