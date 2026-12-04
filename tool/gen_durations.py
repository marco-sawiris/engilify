#!/usr/bin/env python3
"""يولّد assets/durations.json: مدة كل إصحاح صوت مستضاف بالثواني.

ليه؟ Cloudflare Pages مش بيدعم Range requests، فالمشغّل مابيعرفش يقرأ آخر
Ogg page (granule position) ولا Content-Length صح، فبيرجّع مدة = 0.
الجدول ده بيخلّي التطبيق يعرف مدة الملف من غير ما يحمّله.

بيقرأ الملفات الأصلية اللي اترفعت على Pages من /tmp/stage (مفيش تنزيل شبكة).
"""
import json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# مجلد الملفات الأصلية لكل استضافة
BASE_DIR = {
    'https://engilify-nosshy.pages.dev/': '/tmp/stage/nosshy',
    'https://engilify-barsoum.pages.dev/': '/tmp/stage/barsoum',
    'https://engilify-drama1.pages.dev/': '/tmp/stage/drama1',
    'https://engilify-drama2.pages.dev/': '/tmp/stage/drama2',
    'https://engilify-drama3.pages.dev/': '/tmp/stage/drama3',
    'https://engilify-drama4.pages.dev/': '/tmp/stage/drama4',
    'https://engilify-psalms.pages.dev/': '/tmp/psdeploy',
    'https://ebible.org/arbnav/mp3/': '/tmp/ob',
}

HOSTED_RE = re.compile(
    r"HostedBook\(\s*'([^']+)'\s*,\s*'([^']*)'\s*,\s*'([^']+)'\s*,\s*'([^']+)'\s*,\s*'([^']+)'"
)
LIST_RE = re.compile(r"const List<HostedBook> (kHosted\w+) = \[(.*?)\n\];", re.S)


def chapters(spec):
    for part in spec.split(','):
        a = part.split('-')
        lo = int(a[0]); hi = int(a[1]) if len(a) > 1 else lo
        for c in range(lo, hi + 1):
            yield c


def hosted_entries():
    src = open(os.path.join(ROOT, 'lib/hosted_audio.dart'), encoding='utf-8').read()
    prefix_of = {'kHostedNosshy': 'nosshy', 'kHostedBarsoum': 'barsoum', 'kHostedDrama': 'drama'}
    out = []
    for name, body in LIST_RE.findall(src):
        prefix = prefix_of[name]
        for base, sub, bid, ext, spec in HOSTED_RE.findall(body):
            d = BASE_DIR[base]
            for c in chapters(spec):
                fn = '%s_%03d.%s' % (bid, c, ext)
                path = os.path.join(d, sub, bid, fn) if sub else os.path.join(d, bid, fn)
                out.append(('%s-%s-%d' % (prefix, bid, c), path))
    # مزامير برسوم ١-٥١ (engilify-psalms)
    for c in range(1, 52):
        out.append(('barsoum-PSA-%d' % c, '/tmp/psdeploy/hymns/%03d.mp3' % c))
    return out


def onav_entries():
    src = open(os.path.join(ROOT, 'lib/tracks.dart'), encoding='utf-8').read()
    block = re.search(r"const List<\(String, int\)> _onavBooks = \[(.*?)\n\];", src, re.S).group(1)
    books = re.findall(r"\('(\w+)',\s*(\d+)\)", block)
    out = []
    for b, (code, n) in enumerate(books):
        for c in range(1, int(n) + 1):
            out.append(('onav-%d-%d' % (b, c),
                        '/tmp/ob/%s/%s_%03d.mp3' % (code, code, c)))
    return out


def probe(path):
    try:
        r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration',
                            '-of', 'csv=p=0', path], capture_output=True, text=True, timeout=60)
        v = float(r.stdout.strip())
        return v if v > 0 else None
    except Exception:
        return None


def main():
    entries = hosted_entries() + onav_entries()
    have = [(k, p) for k, p in entries if os.path.exists(p)]
    missing = [(k, p) for k, p in entries if not os.path.exists(p)]
    print('entries: %d, found: %d, missing: %d' % (len(entries), len(have), len(missing)))
    for k, p in missing[:20]:
        print('  missing', k, p)
    with ThreadPoolExecutor(max_workers=16) as ex:
        durs = list(ex.map(lambda kp: probe(kp[1]), have))
    table, bad = {}, []
    for (k, p), d in zip(have, durs):
        if d is None:
            bad.append((k, p))
        else:
            table[k] = int(round(d))
    print('probed: %d, unreadable: %d' % (len(table), len(bad)))
    for k, p in bad[:10]:
        print('  bad', k, p)
    out = os.path.join(ROOT, 'assets/durations.json')
    with open(out, 'w', encoding='utf-8') as f:
        json.dump(dict(sorted(table.items())), f, separators=(',', ':'))
    print('wrote %s: %d entries, %d bytes' % (out, len(table), os.path.getsize(out)))
    print('sample:', list(sorted(table.items()))[:3])


if __name__ == '__main__':
    main()
