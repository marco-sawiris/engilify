#!/usr/bin/env python3
"""Insert the "Kyrie eleison x41" part into the St-Takla Agpeya JSON.

The source pages say "كيرياليسون (يا رب ارحم) 41 مرة" once before each
"قدوس قدوس قدوس" part, and in midnight prayer also before both
"الثلاث تقديسات" parts. The first parser dropped that line (it sits between
two headings), so it is added here as a part with a repeat count, not 41 lines.

Usage: add_kyrie.py <agpeya_hours.json>   (idempotent)
"""
import json
import sys

TITLE = 'كيريي إيليسون (يا رب ارحم) ٤١ مرة'
LINES = ['كيريي إيليسون، كيريي إيليسون، يا رب ارحم.', 'كيريي إيليسون، كيريي إيليسون، ارحمنا يا الله.', 'كيريي إيليسون، كيريي إيليسون، اسمعنا وارحمنا.', 'كيريي إيليسون، كيريي إيليسون، كيريي إيليسون.', 'كيريي إيليسون، كيريي إيليسون.']
PART = {'t': TITLE, 'p': LINES, 'n': 41}
# midnight: page has 4 occurrences (before قدوس x2 and الثلاث تقديسات x2 of the 2nd/3rd services)
MIDNIGHT_TRIPLE = {23, 27}


def main():
    p = sys.argv[1]
    d = json.load(open(p, encoding='utf-8'))
    for key, h in d['hours'].items():
        if any(s['t'] == TITLE for s in h['sections']):
            continue
        out = []
        for i, s in enumerate(h['sections']):
            if s['t'] == 'قدوس قدوس قدوس' or (key == 'midnight' and i in MIDNIGHT_TRIPLE):
                out.append(dict(PART))
            out.append(s)
        h['sections'] = out
        print(key, sum(1 for s in out if s['t'] == TITLE))
    json.dump(d, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
