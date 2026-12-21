#!/usr/bin/env python3
"""Block-level audio alignment for the Agpeya hours (Engilify).

Same idea as tool/align_timings.py (faster-whisper word timestamps + difflib
on normalised Arabic), but the blocks are the Agpeya *sentences* — the same
unit the reader highlights — and there is NO interpolation: a block whose
first word was not found in the transcript is written as -1 and reported.

Usage
  python3 tool/align_agpeya.py --entry agpeya-terce --reader barsoum
  python3 tool/align_agpeya.py --entry agpeya-terce --reader barsoum --url ...

Output: assets/agpeya_timings_v2.json
  { "<entry>": { "<reader>": {"blocks": [ms|-1, ...], "sections": [n, ...],
                              "report": {...} } } }
"""

import argparse
import json
import os
import re
import subprocess
import sys
import time
import difflib

for _s in (sys.stdout, sys.stderr):
    try:
        _s.reconfigure(encoding='utf-8', errors='replace')
    except Exception:
        pass

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HOURS = os.path.join(ROOT, 'assets', 'local_content', 'agpeya_hours.json')
OUT = os.path.join(ROOT, 'assets', 'agpeya_timings_v2.json')
SR = 16000
CHUNK_S = 240

# reader slug -> file number per hour (from lib/hosted_audio.dart kAgpeyaFiles)
FILES = {
    'barsoum': {'agpeya-prime': '01', 'agpeya-terce': '02', 'agpeya-sext': '03',
                'agpeya-none': '04', 'agpeya-vespers': '05',
                'agpeya-compline': '06', 'agpeya-midnight': '07'},
    'boles': {'agpeya-prime': '02', 'agpeya-terce': '03', 'agpeya-sext': '04',
              'agpeya-none': '05', 'agpeya-vespers': '06',
              'agpeya-compline': '07'},
    'adelmaher': {'agpeya-prime': '01', 'agpeya-terce': '01', 'agpeya-sext': '01',
                  'agpeya-none': '01', 'agpeya-vespers': '02',
                  'agpeya-compline': '02'},
    'abufam': {'agpeya-prime': '01', 'agpeya-terce': '02', 'agpeya-sext': '03',
               'agpeya-none': '04', 'agpeya-vespers': '05',
               'agpeya-compline': '06'},
    'gerges': {'agpeya-prime': '01', 'agpeya-sext': '02',
               'agpeya-vespers': '03', 'agpeya-compline': '03'},
    'sater': {'agpeya-prime': '01', 'agpeya-terce': '02', 'agpeya-sext': '03',
              'agpeya-none': '04', 'agpeya-vespers': '05',
              'agpeya-compline': '06'},
}
HOST = 'https://engilify-agpeya.pages.dev/'

# hour id -> key in assets/local_content/agpeya_hours.json
HOUR_KEY = {
    'agpeya-prime': 'prime', 'agpeya-terce': 'terce', 'agpeya-sext': 'sext',
    'agpeya-none': 'none', 'agpeya-vespers': 'vespers',
    'agpeya-compline': 'compline', 'agpeya-midnight': 'midnight',
}


# ── نص الأجبية: نفس تقسيم agpeyaSentences في lib/content/agpeya_sentences.dart
_AR_LETTERS = re.compile(r'[\u0621-\u064A]')


def agpeya_sentences(paragraph):
    s = (paragraph or '').strip()
    if not s:
        return []
    out, buf = [], []
    for i, ch in enumerate(s):
        buf.append(ch)
        if ch in '.!?؟…':
            nxt = s[i + 1] if i + 1 < len(s) else ''
            if nxt == '' or nxt == ' ':
                t = ''.join(buf).strip()
                if t:
                    out.append(t)
                buf = []
    rest = ''.join(buf).strip()
    if rest:
        out.append(rest)
    clean = []
    for t in out:
        if len(_AR_LETTERS.findall(t)) < 3 and clean:
            clean[-1] = clean[-1] + ' ' + t
        else:
            clean.append(t)
    return clean or out


def load_blocks(entry):
    """(blocks, section_index_of_block) بترتيب العرض."""
    data = json.load(open(HOURS, encoding='utf-8'))
    secs = data['hours'][HOUR_KEY[entry]]['sections']
    blocks, sec_of = [], []
    for si, sec in enumerate(secs):
        for p in sec.get('p') or []:
            for sent in agpeya_sentences(p):
                blocks.append(sent)
                sec_of.append(si)
    return blocks, sec_of, len(secs)


# ── تطبيع ومحاذاة (نفس منطق align_timings.py، من غير أي تقدير)
def norm(s):
    s = re.sub(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]', '', s)
    s = (s.replace('ٱ', 'ا').replace('أ', 'ا').replace('إ', 'ا').replace('آ', 'ا')
          .replace('ى', 'ي').replace('ة', 'ه'))
    s = re.sub(r'[^\u0621-\u064A ]', ' ', s)
    return s.split()


def align(blocks, words):
    """بترجع (starts_ms list بنفس طول blocks، عدد اللي اتطابق). -1 = مش متطابق."""
    tw = []
    for start, _end, w in words:
        n = norm(w)
        if n:
            tw.append((start, n[0]))
    bt, bi = [], []
    for i, b in enumerate(blocks):
        for w in norm(b):
            bt.append(w)
            bi.append(i)
    first = {}
    if tw and bt:
        sm = difflib.SequenceMatcher(None, [w for _, w in tw], bt, autojunk=False)
        for a, b, n in sm.get_matching_blocks():
            for k in range(n):
                i = bi[b + k]
                if i not in first:
                    first[i] = tw[a + k][0]
    starts, last, anchored = [], -1.0, 0
    for i in range(len(blocks)):
        t = first.get(i)
        if t is not None and t >= last:
            starts.append(int(round(t * 1000)))
            last = t
            anchored += 1
        else:
            starts.append(-1)
    return starts, anchored


def fetch(url, dest):
    if os.path.exists(dest) and os.path.getsize(dest) > 1000:
        return dest
    subprocess.run(['curl', '-sSL', '--max-time', '600', '-o', dest, url], check=True)
    return dest


def decode_pcm(path):
    import av
    import numpy as np
    parts = []
    with av.open(path) as c:
        st = c.streams.audio[0]
        res = av.AudioResampler(format='flt', layout='mono', rate=SR)
        for frame in c.decode(st):
            for f in res.resample(frame):
                parts.append(f.to_ndarray().reshape(-1))
        for f in res.resample(None):
            parts.append(f.to_ndarray().reshape(-1))
    if not parts:
        return np.zeros(0, dtype='float32')
    return np.concatenate(parts).astype('float32')


def transcribe(model, pcm, cache, beam=1, vad=True):
    if os.path.exists(cache):
        try:
            return json.load(open(cache, encoding='utf-8'))
        except Exception:
            pass
    import gc
    total = len(pcm) / float(SR)
    words, off = [], 0.0
    while off < total - 0.5:
        a = int(off * SR)
        b = int(min(off + CHUNK_S, total) * SR)
        seg, _ = model.transcribe(pcm[a:b], language='ar', word_timestamps=True,
                                  vad_filter=vad, condition_on_previous_text=False,
                                  beam_size=beam)
        for s in seg:
            for w in s.words or []:
                words.append([round(w.start + off, 3), round(w.end + off, 3), w.word])
        gc.collect()
        off += CHUNK_S
    json.dump(words, open(cache, 'w', encoding='utf-8'), ensure_ascii=False)
    return words


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--entry', default='agpeya-terce')
    ap.add_argument('--reader', default='barsoum')
    ap.add_argument('--url', default=None)
    ap.add_argument('--model', default='small')
    ap.add_argument('--workdir', default='/kaggle/working/agpeya')
    args = ap.parse_args()

    os.makedirs(args.workdir, exist_ok=True)
    url = args.url or (HOST + args.reader + '/' + FILES[args.reader][args.entry] + '.opus')
    print('audio:', url, flush=True)

    blocks, sec_of, nsecs = load_blocks(args.entry)
    print('blocks:', len(blocks), 'sections:', nsecs, flush=True)

    t0 = time.time()
    raw = fetch(url, os.path.join(args.workdir, 'audio.opus'))
    pcm = decode_pcm(raw)
    print('duration: %.1fs' % (len(pcm) / SR), flush=True)

    from faster_whisper import WhisperModel
    # على Kaggle الـpip بيرفع ctranslate2 لنسخة أحدث من درايفر الـGPU، فبنقع
    # على الـCPU تلقائيًا بدل ما التشغيل يفشل.
    model = None
    for dev, ct in (('cuda', 'float16'), ('cpu', 'int8')):
        try:
            model = WhisperModel(args.model, device=dev, compute_type=ct)
            print('model on', dev, ct, flush=True)
            break
        except Exception as e:
            print('model failed on', dev, repr(e)[:160], flush=True)
    if model is None:
        raise SystemExit('no usable whisper device')
    words = transcribe(model, pcm, os.path.join(args.workdir, 'words.json'))
    print('words:', len(words), flush=True)

    starts, anchored = align(blocks, words)
    elapsed = time.time() - t0
    failed = [i for i, s in enumerate(starts) if s < 0]
    print('anchored: %d/%d (%.1f%%)  failed: %d  elapsed: %.0fs'
          % (anchored, len(blocks), 100.0 * anchored / max(1, len(blocks)),
             len(failed), elapsed), flush=True)

    out = {}
    if os.path.exists(OUT):
        try:
            out = json.load(open(OUT, encoding='utf-8'))
        except Exception:
            out = {}
    out.setdefault(args.entry, {})[args.reader] = {
        'blocks': starts,
        'sections': sec_of,
        'report': {
            'total': len(blocks), 'anchored': anchored,
            'failed': len(failed), 'elapsed_s': round(elapsed, 1),
            'model': args.model, 'audio': url,
        },
    }
    json.dump(out, open(OUT, 'w', encoding='utf-8'), ensure_ascii=False)
    print('wrote', OUT, flush=True)
    print('FAILED_BLOCKS', json.dumps(failed[:80]), flush=True)


if __name__ == '__main__':
    main()
