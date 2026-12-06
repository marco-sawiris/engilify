#!/usr/bin/env python3
"""Per-verse audio alignment for the Engilify readers.

For one book + chapter range this script:
  1. reads the chapter audio URL out of lib/hosted_audio.dart (single source of truth),
  2. downloads it and converts to 16 kHz mono wav with ffmpeg,
  3. transcribes it with faster-whisper (Arabic, word timestamps),
  4. matches the transcript to the canonical verse text (assets/bible.json,
     assets/deutero.json) with difflib on normalised Arabic tokens,
  5. writes one start time per verse, in milliseconds, into assets/timings.json
     under the same key shape the app already reads
     ('barsoum-mark1', 'drama-luke1', 'nasshi-mark1', ...).

Verses whose first word was not found in the transcript are filled by linear
interpolation between the nearest anchored verses (proportional to verse
length). The report line for each chapter says how many verses were anchored
and how many were interpolated.

Resumable: wav + transcript are cached in --workdir, and a chapter that is
already in assets/timings.json is skipped unless --force is given.

Usage
  python3 tool/align_timings.py --list
  python3 tool/align_timings.py --voice barsoum --book MAT --chapters 1-28
  python3 tool/align_timings.py --voice nosshy --book LUK --chapters 1-24 --beam 1
  python3 tool/align_timings.py --voice barsoum --book PRO --chapters 1-31 --dry-run

Notes
  * Barsoum Psalms are numbered 52-151 (Coptic numbering); Psalm 151 has no
    canonical text here, so it is reported as skipped, not interpolated.
  * ECC/SNG ship a chapter file 0 which is a title/intro track; it has no verse
    text and is skipped the same way.
  * Local-only chapters (barsoum Mark 1, nosshy Mark 1-2) are not hosted, so
    they never appear in the hosted tables and are not touched here.
"""

import argparse
import gzip
import json
import os
import re
import subprocess
import sys
import time
import difflib

# ويندوز بيفتح الملفات والطرفية بترميز cp1252، والعربي بيرمي عليها. بنجبر UTF-8.
for _s in (sys.stdout, sys.stderr):
    try:
        _s.reconfigure(encoding='utf-8', errors='replace')
    except Exception:
        pass

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HOSTED = os.path.join(ROOT, 'lib', 'hosted_audio.dart')
BIBLE = os.path.join(ROOT, 'assets', 'bible.json')
BIBLE_GZ = os.path.join(ROOT, 'assets', 'bible.json.gz')
DEUTERO = os.path.join(ROOT, 'assets', 'deutero.json')
TIMINGS = os.path.join(ROOT, 'assets', 'timings.json')

VOICE_PREFIX = {'barsoum': 'barsoum', 'nosshy': 'nasshi', 'drama': 'drama'}

# deuterocanonical books: hosted id -> name used in assets/deutero.json
DEUTERO_NAME = {
    '1MA': 'المكابيين الأول',
    '2MA': 'المكابيين الثاني',
    'SIR': 'يشوع بن سيراخ',
    'TOB': 'طوبيا',
    'WIS': 'الحكمة',
    'BAR': 'باروخ',
    'JDT': 'يهوديت',
}


# ---------------------------------------------------------------- hosted audio
def parse_hosted():
    """{voice: {book_id: dict(base, sub, ext, chapters, bookIndex)}} from hosted_audio.dart."""
    src = open(HOSTED, encoding='utf-8').read()
    out = {}
    for voice, const in (('nosshy', 'kHostedNosshy'), ('barsoum', 'kHostedBarsoum'), ('drama', 'kHostedDrama')):
        m = re.search(r'const List<HostedBook> ' + const + r' = \[(.*?)\n\];', src, re.S)
        if not m:
            continue
        books = {}
        for line in m.group(1).splitlines():
            mm = re.search(r"HostedBook\('([^']*)', '([^']*)', '([^']*)', '([^']*)', '([^']*)'(.*)\)", line)
            if not mm:
                continue
            tail = mm.group(6)
            bi = re.search(r'bookIndex: (\d+)', tail)
            books[mm.group(3)] = dict(id=mm.group(3), base=mm.group(1), sub=mm.group(2), ext=mm.group(4),
                                      chapters=mm.group(5), bookIndex=int(bi.group(1)) if bi else None)
        out[voice] = books
    return out


def chapter_list(spec):
    """'1-5,7' -> [1,2,3,4,5,7]"""
    out = []
    for part in spec.split(','):
        ab = part.split('-')
        a = int(ab[0])
        b = int(ab[1]) if len(ab) > 1 else a
        out.extend(range(a, b + 1))
    return out


def audio_url(book, chapter):
    sub = book['sub'] + '/' if book['sub'] else ''
    return '{}{}{}/{}_{}.{}'.format(book['base'], sub, book['id'], book['id'],
                                    str(chapter).zfill(3), book['ext'])


# ---------------------------------------------------------------- verse text
def load_bible():
    if os.path.exists(BIBLE):
        return json.load(open(BIBLE, encoding='utf-8'))
    return json.load(gzip.open(BIBLE_GZ))


def verses_for(book):
    """List of chapters (list of verse strings) for a hosted book, or None."""
    if book['id'] in DEUTERO_NAME:
        d = json.load(open(DEUTERO, encoding='utf-8'))
        for b in d['books']:
            if b['n'] == DEUTERO_NAME[book['id']]:
                return b['c']
        return None
    if book['bookIndex'] is None:
        return None
    return load_bible()['books'][book['bookIndex']]['c']


def book_key(book):
    """English book name used inside the timings key: barsoum-mark1, drama-luke1."""
    if book['id'] in DEUTERO_NAME:
        name = {'1MA': '1maccabees', '2MA': '2maccabees', 'SIR': 'sirach',
                'TOB': 'tobit', 'WIS': 'wisdom', 'BAR': 'baruch', 'JDT': 'judith'}[book['id']]
        return name
    b = load_bible()['books'][book['bookIndex']]
    return b['e'].lower().replace(' ', '')


# ---------------------------------------------------------------- alignment
def norm(s):
    s = re.sub(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]', '', s)
    s = (s.replace('ٱ', 'ا').replace('أ', 'ا').replace('إ', 'ا').replace('آ', 'ا')
          .replace('ى', 'ي').replace('ة', 'ه'))
    s = re.sub(r'[^\u0621-\u064A ]', ' ', s)
    return s.split()


def align(verses, words, duration):
    """Return (starts_ms list, anchored count). words: [(start, end, text)]."""
    tw = []
    for start, _end, w in words:
        n = norm(w)
        if n:
            tw.append((start, n[0]))
    vt, vi = [], []
    for i, v in enumerate(verses):
        for w in norm(v):
            vt.append(w)
            vi.append(i)
    first = {}
    if tw and vt:
        sm = difflib.SequenceMatcher(None, [w for _, w in tw], vt, autojunk=False)
        for a, b, n in sm.get_matching_blocks():
            for k in range(n):
                v = vi[b + k]
                if v not in first:
                    first[v] = tw[a + k][0]
    # keep only monotonically increasing anchors (repeated refrains can re-anchor)
    anchors, last = {}, -1.0
    for i in range(len(verses)):
        t = first.get(i)
        if t is not None and t > last:
            anchors[i] = t
            last = t
    # interpolate the rest between neighbours, proportional to verse length
    lens = [max(len(v), 1) for v in verses]
    starts = [None] * len(verses)
    for i, t in anchors.items():
        starts[i] = t
    known = sorted(anchors)
    if not known:
        total = sum(lens)
        acc = 0.0
        for i, l in enumerate(lens):
            starts[i] = duration * acc / total if total else 0.0
            acc += l
    else:
        if known[0] > 0:
            span = anchors[known[0]]
            total = sum(lens[:known[0]])
            acc = 0.0
            for i in range(known[0]):
                starts[i] = span * acc / total if total else 0.0
                acc += lens[i]
        for a, b in zip(known, known[1:]):
            if b == a + 1:
                continue
            span = anchors[b] - anchors[a]
            total = sum(lens[a:b + 1])
            acc = lens[a]
            for i in range(a + 1, b):
                starts[i] = anchors[a] + span * acc / total
                acc += lens[i]
        if known[-1] < len(verses) - 1:
            span = max(duration - anchors[known[-1]], 0.0)
            total = sum(lens[known[-1]:])
            acc = lens[known[-1]]
            for i in range(known[-1] + 1, len(verses)):
                starts[i] = anchors[known[-1]] + span * acc / total
                acc += lens[i]
    return [int(round(t * 1000)) for t in starts], len(anchors)


# ---------------------------------------------------------------- per chapter
def fetch(url, dest):
    """ينزّل الملف بـurllib (مفيش curl خارجي)."""
    if os.path.exists(dest) and os.path.getsize(dest) > 1000:
        return dest
    import urllib.request
    tmp = dest + '.part'
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (engilify-align)'})
    with urllib.request.urlopen(req, timeout=180) as r, open(tmp, 'wb') as fh:
        while True:
            chunk = r.read(1 << 20)
            if not chunk:
                break
            fh.write(chunk)
    os.replace(tmp, dest)
    return dest


SR = 16000


def decode_pcm(path):
    """يفك أي صيغة (opus/mp3/ogg) لـfloat32 مونو 16k بـPyAV، من غير ffmpeg خارجي."""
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


def duration_of(pcm):
    return len(pcm) / float(SR)


CHUNK_S = 240


def transcribe(model, pcm, cache, beam, vad):
    """بيفرّغ الصوت في قطع CHUNK_S (الذاكرة ضيقة)، وتوقيتات الكلمات بترجع لبداية الملف."""
    if os.path.exists(cache):
        try:
            return json.load(open(cache, encoding='utf-8'))
        except Exception:
            pass
    import gc
    total = duration_of(pcm)
    words = []
    off = 0.0
    while off < total - 0.5:
        a = int(off * SR)
        b = int(min(off + CHUNK_S, total) * SR)
        seg, _info = model.transcribe(pcm[a:b], language='ar', word_timestamps=True,
                                      vad_filter=vad, condition_on_previous_text=False,
                                      beam_size=beam)
        for s in seg:
            for w in s.words or []:
                words.append([round(w.start + off, 3), round(w.end + off, 3), w.word])
        gc.collect()
        off += CHUNK_S
    with open(cache, 'w', encoding='utf-8') as _f:
        json.dump(words, _f, ensure_ascii=False)
    return words


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--voice', choices=['barsoum', 'nosshy', 'drama'])
    ap.add_argument('--book')
    ap.add_argument('--chapters', default='')
    ap.add_argument('--workdir', default='/tmp/align')
    ap.add_argument('--model', default='small')
    ap.add_argument('--beam', type=int, default=1)
    ap.add_argument('--threads', type=int, default=1)
    ap.add_argument('--device', default='cpu', help='cpu أو cuda')
    ap.add_argument('--compute', default='int8', help='int8 / float16 / int8_float16')
    ap.add_argument('--no-vad', action='store_true')
    ap.add_argument('--force', action='store_true')
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--commit', action='store_true',
                    help='git commit assets/timings.json after the book finishes')
    ap.add_argument('--list', action='store_true')
    args = ap.parse_args()

    hosted = parse_hosted()
    if args.list:
        for voice, books in hosted.items():
            print('==', voice, len(books), 'books')
            for bid, b in books.items():
                print('  {:4s} {:8s} {}'.format(bid, b['chapters'], b['base']))
        return 0
    if not (args.voice and args.book):
        ap.error('--voice and --book are required (or use --list)')
    books = hosted[args.voice]
    if args.book not in books:
        ap.error('book {} not hosted for {}'.format(args.book, args.voice))
    book = books[args.book]
    chapters = chapter_list(args.chapters) if args.chapters else chapter_list(book['chapters'])
    verses = verses_for(book)
    prefix = VOICE_PREFIX[args.voice]
    keybase = book_key(book)

    work = os.path.join(args.workdir, args.voice, args.book)
    os.makedirs(work, exist_ok=True)
    timings = json.load(open(TIMINGS, encoding='utf-8')) if os.path.exists(TIMINGS) else {}

    model = None
    added, skipped, report = 0, [], []
    for ch in chapters:
        key = '{}-{}{}'.format(prefix, keybase, ch)
        if key in timings and not args.force:
            skipped.append(ch)
            continue
        if verses is None or ch < 1 or ch > len(verses):
            print('skip {} ch{}: no canonical text'.format(key, ch), flush=True)
            continue
        if args.dry_run:
            print('would do {} ({} verses)'.format(key, len(verses[ch - 1])), flush=True)
            continue
        try:
            t0 = time.time()
            audio = fetch(audio_url(book, ch), os.path.join(work, '{}_{:03d}.{}'.format(args.book, ch, book['ext'])))
            pcm = decode_pcm(audio)
            if model is None:
                from faster_whisper import WhisperModel
                model = WhisperModel(args.model, device=args.device, compute_type=args.compute,
                                     cpu_threads=args.threads)
            words = transcribe(model, pcm, os.path.join(work, '{}_{:03d}.words.json'.format(args.book, ch)),
                               args.beam, not args.no_vad)
            dur = duration_of(pcm)
            starts, anchored = align(verses[ch - 1], words, dur)
            timings[key] = starts
            added += 1
            line = '{} ch{:>3} verses={:>3} anchored={:>3} audio={:>6.1f}s took={:>5.0f}s first={:>6.2f}s'.format(
                key, ch, len(starts), anchored, dur, time.time() - t0, starts[0] / 1000.0)
            print(line, flush=True)
            report.append(dict(key=key, verses=len(starts), anchored=anchored,
                               audio=round(dur, 1), took=round(time.time() - t0, 1)))
            # كل إصحاح بيتكتب على طول: الجهاز نواة واحدة والذاكرة ضيقة، فأي قتل للعملية
            # ما يضيّعش أكتر من الإصحاح اللي شغال.
            json.dump(timings, open(TIMINGS, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
        except Exception as _e:
            print('FAILED {} ch{}: {}: {}'.format(key, ch, type(_e).__name__, _e), flush=True)
            try:
                json.dump(timings, open(TIMINGS, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            except Exception:
                pass
            continue
        if added % 5 == 0:
            json.dump(timings, open(TIMINGS, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            print('  ... wrote timings.json ({} keys)'.format(len(timings)), flush=True)
            if args.commit:
                # safety checkpoint: never leave finished chapters only in /tmp.
                # best effort: على جهاز من غير git الـjson مكتوب على الديسك أصلاً.
                try:
                    subprocess.run(['git', 'add', 'assets/timings.json'], cwd=ROOT, check=True)
                    subprocess.run(['git', '-c', 'user.name=Marco Sawiris',
                                    '-c', 'user.email=marco.sawiris@users.noreply.github.com',
                                    'commit', '-q', '-m', 'Timings: {} {} ch {} partial ({} chapters)'.format(
                                        args.voice, args.book, ch, added)], cwd=ROOT, check=True)
                    print('  ... checkpoint commit', flush=True)
                except Exception:
                    print('  ... (no git here - timings.json written to disk)', flush=True)

    if added and not args.dry_run:
        json.dump(timings, open(TIMINGS, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
        rep = os.path.join(work, 'report.json')
        json.dump(report, open(rep, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
        tot_v = sum(r['verses'] for r in report)
        tot_a = sum(r['anchored'] for r in report)
        print('DONE {} chapters={} verses={} anchored={} ({:.1f}%) keys={}'.format(
            args.book, added, tot_v, tot_a, 100.0 * tot_a / max(tot_v, 1), len(timings)), flush=True)
        if args.commit:
            msg = ('Timings: {} {} {} - {} chapters, {} verses, {:.1f}% anchored '
                   '(faster-whisper small + difflib)').format(
                args.voice, args.book, 'ch ' + str(chapters[0]) + '-' + str(chapters[-1]) if chapters else '',
                added, tot_v, 100.0 * tot_a / max(tot_v, 1))
            try:
                subprocess.run(['git', 'add', 'assets/timings.json'], cwd=ROOT, check=True)
                subprocess.run(['git', '-c', 'user.name=Marco Sawiris',
                                '-c', 'user.email=marco.sawiris@users.noreply.github.com',
                                'commit', '-q', '-m', msg], cwd=ROOT, check=True)
                head = subprocess.check_output(['git', 'rev-parse', '--short', 'HEAD'], cwd=ROOT).decode().strip()
                print('COMMITTED {} {}'.format(head, msg), flush=True)
            except Exception:
                print('  (no git here - timings.json written to disk)', flush=True)
    if skipped:
        print('already had {} chapters: {}'.format(len(skipped), skipped), flush=True)
    return 0


if __name__ == '__main__':
    sys.exit(main())
