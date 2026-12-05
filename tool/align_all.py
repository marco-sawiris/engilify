#!/usr/bin/env python3
"""Cross-platform runner for tool/align_timings.py (Windows / macOS / Linux).

    python tool/align_all.py                 # nosshy first, then barsoum, then drama
    python tool/align_all.py nosshy          # one reader only
    set MODEL=base & python tool/align_all.py      (Windows)
    MODEL=base python3 tool/align_all.py           (macOS / Linux)

Resumable: a chapter already in assets/timings.json is skipped.
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOL = os.path.join(ROOT, 'tool', 'align_timings.py')
MODEL = os.environ.get('MODEL', 'small')
THREADS = os.environ.get('THREADS', str(os.cpu_count() or 4))
WORKDIR = os.environ.get('WORKDIR', os.path.join(os.path.expanduser('~'), 'align-cache'))
VOICES = sys.argv[1:] or ['nosshy', 'barsoum', 'drama']


def books(voice):
    out = subprocess.run([sys.executable, TOOL, '--list'], capture_output=True, text=True).stdout
    on = False
    for line in out.splitlines():
        if line.startswith('=='):
            on = line.split()[1] == voice
            continue
        if on and line.strip():
            parts = line.split()
            if len(parts) >= 2:
                yield parts[0], parts[1]


for voice in VOICES:
    for book, chapters in books(voice):
        print(f'== {voice} {book} {chapters}', flush=True)
        subprocess.run([sys.executable, TOOL, '--voice', voice, '--book', book,
                        '--chapters', chapters, '--model', MODEL, '--threads', THREADS,
                        '--workdir', WORKDIR, '--commit'])
print('ALL DONE')
