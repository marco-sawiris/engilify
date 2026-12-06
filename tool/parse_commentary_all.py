#!/usr/bin/env python3
"""Parse crawled St-Takla commentary pages (Fekry + Malaty) for every non-gospel book
into assets/local_content/commentary_<key>_<author>.json.

Usage: parse_commentary_all.py <tafsir.json> <raw_dir> <app_dir>
Gospels (39-42) are skipped: their verified assets already exist.
"""
import hashlib
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from parse_commentary_html import parse_page, AUTHORS

# book dir name -> app book index (bible.json 0-65, deutero 66-72)
FEKRY = {
    '01-Sefr-El-Takween': 0, '02-Sefr-El-Khoroug': 1, '03-Sefr-El-Lawyeen': 2,
    '04-Sefr-El-Adad': 3, '05-Sefr-El-Tathneya': 4, '06-Sefr-Yashoue': 5,
    '07-Sefr-El-Kodah': 6, '08-Sefr-Raouth': 7, '09-Sefr-Samoil-El-Awal': 8,
    '10-Sefr-Samoel-El-Thany': 9, '11-Sefr-Molook-El-Awal': 10,
    '12-Sefr-Molouk-El-Thani': 11, '13-Sefr-Akhbar-El-Ayam-El-Awal': 12,
    '14-Sefr-Akhbaar-Al-Aiam-El-Thane': 13, '15-Sefr-Ezra': 14,
    '16-Sefr-Nahamia': 15, '17-Sefr-Tobit': 66, '19-Sefr-Astir': 16,
    '20-Sefr-Ayoub': 17, '21-Sefr-El-Mazameer': 18, '23-Sefr-El-Gamaa': 20,
    '24-Seft-Nashid-El-Anshad': 21, '27-Sefr-Asheia': 22, '28-Sefr-Armia': 23,
    '29-Sefr-Marathy-Ermia': 24, '30-Sefr-Baroukh': 70, '31-Sefr-Hazkyal': 25,
    '32-Sefr-Danial': 26, '33-Sefr-Hoshae': 27, '36-Sefr-Obedia': 30,
    '37-Sefr-Younan': 31, '38-Sefr-Mikha': 32, '42-Sefr-Hegy': 36,
    '43-Sefr-Zakarya': 37, '44-Sefr-Malakhi': 38,
    '45-Sefr-Makabyeen-El-Awal': 71, '46-Sefr-Makabieen-El-Thany': 72,
    '01-Engeel-Matta': 39, '02-Engil-Morkos': 40, '03-Enjil-Loka': 41,
    '04-Enjeel-Youhanna': 42, '05-Sefr-A3mal-El-Rosol': 43,
    '06-Resalet-Romya': 44, '07-Resalet-Coronthos-1': 45,
    '08-Resalet-Corenthis-2': 46, '09-Resalet-Ghalatya': 47,
    '10-Resalet-Afasos': 48, '12-Resalet-Kolosy': 50,
    '15-Resalet-Timothawos-1': 53, '16-Resalet-Temothawos-2': 54,
    '17-Resalet-Titas': 55, '18-Resalet-Felimoun': 56,
    '19-Resalet-3ebranieen': 57, '20-Resalet-Ya3koub': 58,
    '21-Resalet-Botros-1': 59, '23-Resalet-Youhanna-1': 61,
    '27-Sefr-El-Ro2ya': 65,
}
MALATY = {
    '01-Sefr-El-Takween': 0, '02-Sefr-El-Khoroug': 1, '03-Sefr-El-Lawyeen': 2,
    '04-Sefr-El-Adad': 3, '05-Sefr-El-Tathneya': 4, '06-Sefr-Yashoue': 5,
    '07-Sefr-El-Kodah': 6, '08-Sefr-Raouth': 7, '09-Sefr-Samoil-El-Awal': 8,
    '10-Sefr-Samoel-El-Thany': 9, '11-Sefr-Molook-El-Awal': 10,
    '12-Sefr-Molouk-El-Thani': 11, '13-Sefr-Akhbar-El-Ayam-El-Awal': 12,
    '14-Sefr-Akhbaar-Al-Aiam-El-Thane': 13, '20-Sefr-Ayoub': 17,
    '21-Sefr-El-Mazameer': 18, '22-Sefr-El-Amthal': 19, '23-Sefr-El-Gamaa': 20,
    '24-Seft-Nashid-El-Anshad': 21, '25-Sefr-El-Hekma': 68,
    '27-Sefr-Asheia': 22, '28-Sefr-Armia': 23, '31-Sefr-Hazkyal': 25,
    '32-Sefr-Danial': 26, '33-Sefr-Hoshae': 27, '34-Sefr-Youil': 28,
    '35-Sefr-Amos': 29, '36-Sefr-Obedia': 30, '37-Sefr-Younan': 31,
    '39-Sefr-Nahoum': 33, '40-Sefr-Habkouk': 34, '42-Sefr-Hegy': 36,
    '43-Sefr-Zakarya': 37,
    '01-Engeel-Matta': 39, '02-Engil-Morkos': 40, '03-Enjil-Loka': 41,
    '04-Enjeel-Youhanna': 42, '05-Sefr-A3mal-El-Rosol': 43,
    '06-Resalet-Romya': 44, '10-Resalet-Afasos': 48, '11-Resalet-Filebby': 49,
    '12-Resalet-Kolosy': 50, '14-Resalet-Tasaloneeky-2': 52,
    '15-Resalet-Timothawos-1': 53, '16-Resalet-Temothawos-2': 54,
    '18-Resalet-Felimoun': 56, '19-Resalet-3ebranieen': 57,
    '23-Resalat-Youhanna-Al-Oula': 61, '24-Risalat-Yohana-Al-Thania': 62,
    '25-Risalat-Uohana-El-Thaletha': 63, '26-Resalet-Yahooza': 64,
    '27-Sefr-El-Ro2ya': 65,
}
AUTHDIR = {'fekry': ('Father-Antonious-Fekry', FEKRY), 'malaty': ('Father-Tadros-Yacoub-Malaty', MALATY)}
GOSPELS = {39, 40, 41, 42}
KEY_OVERRIDES = {}


def key_of(name):
    return name.lower().replace(' ', '')


def main():
    crawl_path, raw, app = sys.argv[1:4]
    crawl = json.load(open(crawl_path, encoding='utf-8'))
    bible = json.load(open(os.path.join(app, 'assets/bible.json'), encoding='utf-8'))['books']
    deut = json.load(open(os.path.join(app, 'assets/deutero.json'), encoding='utf-8'))['books']
    names = [b['e'] for b in bible] + [b['e'] for b in deut]
    chcounts = [len(b['c']) for b in bible] + [len(b['c']) for b in deut]

    # index crawled pages: (authdir, bookdir, chapter) -> url
    pages = {}
    for u, v in crawl.items():
        if not v:
            continue
        m = re.search(r'Testament/(Father-[^/]+)/(\d+-[^/]+)/[^/]*__(\d+)-Chapter-(\d+)\.html$', u)
        if m:
            pages[(m.group(1), m.group(2), int(m.group(4)))] = u

    for author, (adir, mapping) in AUTHDIR.items():
        for bdir, bidx in sorted(mapping.items(), key=lambda kv: kv[1]):
            if bidx in GOSPELS:
                continue
            chapters = {}
            missing_ch = []
            for ch in range(1, chcounts[bidx] + 1):
                u = pages.get((adir, bdir, ch))
                if not u:
                    missing_ch.append(ch)
                    continue
                fn = os.path.join(raw, hashlib.md5(u.encode()).hexdigest() + '.html')
                if not os.path.exists(fn):
                    missing_ch.append(ch)
                    continue
                try:
                    sections = parse_page(fn)
                except Exception:
                    missing_ch.append(ch)
                    continue
                if sections:
                    chapters[str(ch)] = [dict(a=author[0], **s) for s in sections]
            if not chapters:
                print(f'{author} {bdir} (book {bidx} {names[bidx]}): NO CHAPTERS')
                continue
            key = key_of(names[bidx])
            out = os.path.join(app, 'assets/local_content', f'commentary_{key}_{author}.json')
            payload = {'author': AUTHORS[author], 'source': 'st-takla.org', 'chapters': chapters}
            with open(out, 'w', encoding='utf-8') as f:
                json.dump(payload, f, ensure_ascii=False, separators=(',', ':'))
            ns = sum(len(v) for v in chapters.values())
            print(f'{key}_{author} (book {bidx}): chapters={len(chapters)}/{chcounts[bidx]} sections={ns}'
                  + (f' missing={missing_ch[:12]}' if missing_ch else ''))


if __name__ == '__main__':
    main()
