#!/usr/bin/env python3
"""Extract the Arabic-letter Coptic (المعرّب) lines from the psalmody and pair them
with their Arabic translation.

Input : assets/local_content/psalmody.json.gz
Output: assets/local_content/psalmody_bilingual.json.gz
        {"entries": {entryId: {"<sectionIndex>": {"mode": "pairs", "rows": [[cop, ar], ...]}}}}

Rules (checked by hand on random samples):
  * a whole Coptic line is paired with the Arabic line that follows it;
  * a Coptic run that sits inside an Arabic line after «:» is split into
    معرّب + عربي in the same row;
  * glossary lines («شرح كلمات: …») and pure Arabic lines stay Arabic only,
    so nothing is ever guessed.

Usage: python3 tool/extract_bilingual.py [psalmody.json.gz] [out.json.gz]
"""
import gzip
import json
import re
import sys

AR = set("""في من على عن الى ان الذي التي الذين هو هي هم ما لا لم لن قد كان كانت هذا هذه ذلك تلك كل بعض غير ثم او بين بعد قبل عند كما حتى لكن يا انت انا نحن له لها لهم به بها عليه عليها فيه فيها منه منها لنا لكم وكان وقال يقول مع اليه وهو التى الله الاله الرب يسوع المسيح المجد الليلويا هلليلويا امين الاب والابن والروح القدس الان وكل اوان والى دهر الدهور ولتباركه كافة الشعوب لان رحمته قويت علينا وحق يدوم الابد قوموا بني النور لنسبح رب القوات لكي ينعم بخلاص نفوسنا عندما نقف امامك جسديا انزع عقولنا نوم الغفله اعطنا يقظه نفهم وقت الصلاه ونرسل لك فوق التمجيد اللائق ونفوز بغفران خطايانا الكثيره محب البشر ها باركوا عبيد القائمين بيت ديار الينا بالليالي ارفعوا ايديكم القديسون يباركك صهيون خلق السماء والارض السلام ايها اليوم العذراء القديس شهر اجل الملك الاله المبارك العظيم لانك دفنار مثل الغير واطس ابن امام ايضا قائلا جميع ايام صار العالم داود اطلب القديسه وفي المقدس الملائكه مخلصنا والده رئيس الدفنار ابانا قائلين ادام الانبا قال السموات الصالح منك الحقيقي المقدسه ربنا النبي عشر لما الطاهر بغير ولما الروح يوحنا ملك هؤلاء غبريال ولا طوباك نياحه اسرائيل اذ الشهداء صرت القدوس نعمه عظيم البار الشهيد ولم مدينه الرسول ومن اليك اورشليم الرسل ولدت هوذا الكلمه قدوس موسي وان ربي الصليب احد اسمه جدا ارسل الثالوث معك وايضا هكذا الاكليل معنا السماويه وقد عمانوئيل ابينا شهاده ابنه معا الحياه والعشرون كثيره اذا تعالوا الطاهره عنا كرامه عظيمه انه بصلوات اما اكليل اكثر ينطق الانبياء ابا اني يقدر الاسقف المسكونه الملكه علوا""".split())

COP = set("""خين نيم ايفول اووه شيري بخرستوس ايسوس انجي بارثينوس ايمون ايماس نوتي سوتيم ابشيري بيما اكليسيس ايتاس انتوك اممون انتيف ميفئي ثاميوس مويسيس انثوتي اسكيني ذوكصاصي اوثيئوس ابسوتير كوزموس يورذانيس هيلبيس اخرستيانوس تيراننوس بيستوس ايتشرو اوتوغموس اغاثوس اذراكون تاجرو اوميت اوميتسافى ماريا هيجين شيروفيم ميثنوتي نان انانكي اترياس اليسون فيرنوفي ابشويس إبشويس إتسا إيفول اڤول إفراشى افراشي إتاف ايتاف إنجى انجي إفطايوت إفمو إثؤواب إنتيف اڤيؤيي اڤيوى شوبي اومو إكسمارؤوت اكسمارؤوت دافيد هيمنودوس إفجو إيتايو إتشرومبي إثنوسوس بيف أوأو أوؤشت إمموف نيف إشفيري روف إسمارؤوت إثفي نيس إيجون بي راسموس أريه إيرون إيرون ثيوتوكوس شيليت كاثاروس سيمني لوغوس اوخيت طوفه امموك إيروف إنتوتك إهموت موي أوناي أوكو أمويني أورثوذوكسوس ثوش يودي يودا ثيليل ايراتف إفريتي جوس إبسالتيس إبيروفيتيس إغرفوكي إميسي إممانوئيل إفريتى تيلونيس إرنوفى إيروك أكشين هيت إهرى إيجوف كانيف إيفول إفشوب توميطانيا إفنوتى أفناى أولى إمبيف جونت هاروؤ إثرونوس إتتوشوسي إستير اوأويني تيهو أنوك خابي جوب ريف كانين نوفي فاي إنسيو إإبشويس إإهري ايجون إنتيف كا شيب إنتوتك آباس إيهوؤ إيتوهوس إنجى إتكورا إنكيمى فوؤ سوتين آنون خابيف لاؤس هوس تينير تشيسى آغاثوس إمماى ناى نان كاطا نيشتى آلأفنوتي أوهي إفتي إسمي آإتفيلي شويف يبى بيتروس آنذرياس يؤانس ياكوبوس فيليبوس ماتثييؤس بارثولوميؤس إكسيريتون نيك إهفيؤيى هاب امباراذوكسون إبؤرو آنيستى إيترياس أجيا إليسون أباهيت بالاس أسميسي ام بيرار أوفش ذياسيكى ثيئتاك سيم نيتس نينيوتى أبراآم إساآك ياكوب إسرائيل ثؤاب إنتاك كي بالين ياكوف نيف فال آف اير كاكى آفناف موكى إف أوؤينى امبيك إرشيشى افئير أووينى باراكليتون أوؤرب ناك إمبينفماتيكون""".split())

STRONG = set(w for w in COP if len(w) >= 3)
GLOSSARY = ('شرح كلمات', 'شرح الكلمات', '_______')


def norm(t):
    t = t.replace('\u0640', '')
    t = re.sub(r'[\u064B-\u0652\u0670]', '', t)
    for a, b in (('أ', 'ا'), ('إ', 'ا'), ('آ', 'ا'), ('ى', 'ي'), ('ة', 'ه'), ('ئ', 'ي'), ('ؤ', 'و')):
        t = t.replace(a, b)
    return t


AR = {norm(w) for w in AR}
COP = {norm(w) for w in COP}
STRONG = {norm(w) for w in STRONG}


def tokens(s):
    out = []
    for w in re.findall(r'[\u0600-\u06FF]+', s):
        if len(w) >= 2:
            out.append(norm(w))
    return out


def seg_stats(s):
    toks = tokens(s)
    if not toks:
        return 0, 0, 0, 0
    a = sum(1 for w in toks if w in AR)
    c = sum(1 for w in toks if w in COP)
    run = best = 0
    for w in toks:
        if w in STRONG:
            run += 1
            best = max(best, run)
        else:
            run = 0
    return len(toks), a, c, best


def kind(p):
    n, a, c, run = seg_stats(p)
    if n == 0 or run < 2:
        return 'ar'
    if a <= 1:
        return 'cop'
    if c > a:
        return 'mix'
    return 'ar'


def is_glossary(p):
    head = p.lstrip(' *_+.v-—')
    return any(head.startswith(g) for g in GLOSSARY) or ' - ' in p and p.count(':') >= 2


def split_mixed(p):
    """سطر عربي فيه جزء قبطي: نرجّع (معرّب, عربي)."""
    segs = [s for s in p.split(':')]
    cop, ara = [], []
    for s in segs:
        n, a, c, run = seg_stats(s)
        if run >= 2 and a <= 1:
            cop.append(s.strip())
        elif a >= 1:
            ara.append(s.strip())
        elif s.strip():
            (cop if run >= 1 else ara).append(s.strip())
    cop_t, ara_t = ': '.join(x for x in cop if x), ': '.join(x for x in ara if x)
    return (cop_t or None), (ara_t or None)


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else 'assets/local_content/psalmody.json.gz'
    out = sys.argv[2] if len(sys.argv) > 2 else 'assets/local_content/psalmody_bilingual.json.gz'
    data = json.load(gzip.open(src))
    result = {}
    sec_with = 0
    rows_cop = 0
    for eid, entry in data['entries'].items():
        secs = {}
        for i, sec in enumerate(entry['sections']):
            paras = [p for p in sec.get('p', [])]
            kinds = [kind(p) for p in paras]
            if 'cop' not in kinds and 'mix' not in kinds:
                continue
            rows = []
            j = 0
            while j < len(paras):
                k = kinds[j]
                p = paras[j]
                if k == 'cop':
                    ar = None
                    if j + 1 < len(paras) and kinds[j + 1] == 'ar':
                        ar = paras[j + 1]
                        j += 1
                    rows.append([p, ar])
                elif k == 'mix' and not is_glossary(p):
                    cop, ara = split_mixed(p)
                    if cop and ara:
                        rows.append([cop, ara])
                    else:
                        rows.append([None, p])
                else:
                    rows.append([None, p])
                j += 1
            if any(r[0] for r in rows):
                secs[str(i)] = {'mode': 'pairs', 'rows': rows}
                sec_with += 1
                rows_cop += sum(1 for r in rows if r[0])
        if secs:
            result[eid] = secs
    payload = {'entries': result}
    with gzip.open(out, 'wt', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, separators=(',', ':'))
    print('sections with pairs:', sec_with, 'rows with معرّب:', rows_cop, '->', out)


if __name__ == '__main__':
    main()
