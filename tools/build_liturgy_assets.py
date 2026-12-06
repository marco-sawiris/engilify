"""يبني ملفات المحتوى اللي جاية من الأنبا تكلا ويضغطها للـAPK.

المصدر: /downloads/{dallal_holy_week,salat_al_sagda,lakan_set}.json
المخرجات: assets/local_content/*.json(.gz) و holy_week/day_XX.json(.gz) + index.json
بنحافظ على الشكل اللي وصل بيه الملف بالحرف: نفس المفاتيح ونفس الترتيب.
"""
import gzip, json, os, sys

SRC = os.environ.get('LITURGY_SRC', '/downloads')
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'local_content')
SRC_FILES = {
    'dallal_holy_week': 'dallal_holy_week-d467dff5.json',
    'salat_al_sagda': 'salat_al_sagda-e0467871.json',
    'lakan_set': 'lakan_set-67f0a926.json',
}

def write(path, obj):
    raw = json.dumps(obj, ensure_ascii=False, separators=(',', ':')).encode()
    with open(path, 'wb') as f:
        f.write(raw)
    with gzip.open(path + '.gz', 'wb', compresslevel=9) as f:
        f.write(raw)
    return len(raw)

def main():
    os.makedirs(OUT, exist_ok=True)
    hw_dir = os.path.join(OUT, 'holy_week')
    os.makedirs(hw_dir, exist_ok=True)
    for name, fn in SRC_FILES.items():
        src = os.path.join(SRC, fn)
        if not os.path.exists(src):
            print('skip (missing):', src); continue
        d = json.load(open(src, encoding='utf-8'))
        if name != 'dallal_holy_week':
            n = write(os.path.join(OUT, name + '.json'), d)
            print(f'{name}.json {n} bytes')
            continue
        # دلل: ملف لكل يوم + فهرس صغير
        index = {k: d[k] for k in ('id', 'title_ar', 'title_en', 'source', 'stats') if k in d}
        days = []
        for i, sec in enumerate(d['sections'], 1):
            fn2 = f'day_{i:02d}'
            n = write(os.path.join(hw_dir, fn2 + '.json'), sec)
            pages = sec.get('pages', [])
            days.append({
                'id': sec.get('id') or fn2,
                'title_ar': sec.get('title_ar', ''),
                'file': f'assets/local_content/holy_week/{fn2}.json',
                'pages': len(pages),
                'paragraphs': sum(len(p.get('paragraphs', [])) for p in pages),
            })
            print(f'  {fn2} {n} bytes  {sec.get("title_ar")}  pages={len(pages)}')
        index['sections'] = days
        write(os.path.join(hw_dir, 'index.json'), index)
        print('holy_week/index.json sections=', len(days))

if __name__ == '__main__':
    main()
