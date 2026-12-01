"""Inspect spreadsheet cells without decoding/decrypting them. Requires xlrd.
Usage: python tool/inspect_liturgical.py PATH > report.json
"""
import collections,json,pathlib,re,sys
import xlrd
root=pathlib.Path(sys.argv[1]);groups={}
for p in sorted(root.rglob('*.xls')):
 g=str(p.relative_to(root)).split('/')[0];a=groups.setdefault(g,collections.Counter());a['files']+=1
 w=xlrd.open_workbook(p,on_demand=True)
 for s in w.sheets():
  for row in s.get_rows():
   for c in row:
    if c.ctype!=1 or not c.value.strip():continue
    t=c.value.strip();a['text_cells']+=1
    if re.search('[\u0600-\u06ff]',t):a['arabic_cells']+=1
    elif re.fullmatch('[A-Za-z0-9+/=\s]+',t) and len(t)>24:a['encoded_like_cells']+=1
 w.release_resources()
print(json.dumps({'decryption_attempted':False,'groups':groups},indent=2))
