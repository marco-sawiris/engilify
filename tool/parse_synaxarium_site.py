"""Rebuild synaxariumEntries from st-takla synaxarium-arabic pages (one fetched text per day).
usage: parse_synaxarium_site.py RAWDIR  -> patches assets/local_content/daily_readings.json"""
import json,re,sys,os
raw=sys.argv[1]; P='assets/local_content/daily_readings.json'
J=json.load(open(P, encoding='utf-8'))
def is_title(p):
    s=p.strip()
    if re.match(r'^(في مثل هذا اليوم|في هذا اليوم|\+|أمثال|مثل)',s): return False
    return len(s)<=120 and ' .' not in s and not re.search(r'(\.|امين|آمين|"|”)\s*$',s)
rep=[];changed=0;checked=0
for day in J['days']:
    f=f"{raw}/{day['gregorian']}.txt"
    if not os.path.exists(f): rep.append((day['gregorian'],'no page'));continue
    t=open(f, encoding='utf-8').read()
    m=re.search(r'\nاليوم (\d+) من الشهر المبارك (\S+?),[^\n]*\n',t)
    if not m: rep.append((day['gregorian'],'no header'));continue
    checked+=1
    cd,cm=int(m.group(1)),m.group(2)
    body=t[m.end():]
    body=re.sub(r'\n\d+- اليوم[^\n]*\n','\n',body,count=1)
    paras=[re.sub(r'\s+',' ',p).strip() for p in re.split(r'\n\s*\n',body)]
    paras=[p for p in paras if p and not p.startswith('|') and not p.startswith('---') and not p.startswith('![') and not re.match(r'^\[?!?\[',p)]
    ents=[]
    for p in paras:
        if is_title(p) or not ents: ents.append({'title':p,'body':[]})
        else: ents[-1]['body'].append(p)
    new=[{'title':e['title'],'body':'\n\n'.join(e['body'])} for e in ents]
    if new!=day.get('synaxariumEntries'): changed+=1
    day['synaxariumEntries']=new
    day['synaxariumMemorials']=[e['title'] for e in new]
    day['synaxariumPresent']=True
    day['synaxariumSource']='st-takla.org synaxarium-arabic (sm=3-7) per-day page'
json.dump(J,open(P,'w', encoding='utf-8'),ensure_ascii=False,indent=1)
print('checked',checked,'changed',changed); print(rep)
