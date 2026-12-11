# تقدم إعادة التصميم الزجاجي — claude/full-glass-redesign-2026-12-10

## قواعد التصنيف
- **زر (Button)**: إجراء مستقل له onTap ويعمل وظيفة (تشغيل، حفظ، فتح شيت). يتحول لـNxButton / NxGlassIconButton.
- **اختيار (Selection tile)**: عنصر داخل قائمة أو شيت له حالة مختار. يبقى GestureDetector بنفس الحالة، ويتحول شكله لكارت زجاجي (NxGlassCard) بدون تغيير السلوك.
- **تحكم مخصص (Custom control)**: حلقة تشغيل، سحب، شريط تقدم. يبقى بنفس الـpainter والـgesture.
- **حاجز (Barrier)**: GestureDetector لإغلاق الشيت. يبقى كما هو.

## الشاشات
| lib/screens/agpeya_screen.dart | منفّذة هيكلياً (بدون تحقق بصري) | InkWell (500)→NxPressable، GestureDetector (652: زر تشغيل)→NxPressable؛ سطحين سماويين (radius 17 و100) → glassSurface بحد سماوي؛ دائرتين navy للحالة: **رجعوا navy صلب** (تراجع بعد المراجعة: التعبئة الشفافة كانت بتقلل تباين مؤشر الآن/المختار)؛ نقط/أشرطة cyan الصلبة مستثناة (accent) |
| lib/screens/bookmarks_screen.dart | منفّذة هيكلياً (بدون تحقق بصري) | InkWell (radius 19)→NxPressable؛ 4 أسطح سماوية → glassSurface/glassCircle بحد سماوي؛ 3 GlassCard عبر الـwrapper؛ شريط العنوان (89) مستثنى (accent bar) |
| lib/screens/search_screen.dart | منفّذة هيكلياً (بدون تحقق بصري) | GestureDetector (نتيجة البحث)→NxPressable؛ بادج سماوي (radius 12)→glassSurface بحد سماوي؛ 3 GlassCard عبر الـwrapper |
| lib/screens/about_screen.dart | منفّذة هيكلياً (بدون تحقق بصري) | 3 GlassCard عبر الـwrapper (CodePen)؛ شارتين سماويتين (radius 10 و12) → glassSurface بحد سماوي محفوظ (التعبئة السماوية اتشالت، والأيقونة سماوية زي الأصل) |
| lib/screens/settings_screen.dart | مغطّاة بالمكونات المشتركة (تحقق بصري مطلوب) | كارت GlassCard واحد عبر الـwrapper؛ عناصر الإعدادات الداخلية (Switch/ListTile من Material) مش ضمن نطاق InkWell/GestureDetector ولم تُعدّل |
| lib/newui/home.dart | مغطّاة بالمكونات المشتركة (تحقق بصري مطلوب) | كل الكروت الفعلية NxGlassCard؛ الخلفية المتدرجة (111) وغلاف الكتاب بالصورة (199) مستثناة: خلفية ومحتوى صورة |
| lib/screens/psalmody_screen.dart | منفّذة هيكلياً (بدون تحقق بصري) | 7 InkWell→NxPressable (5 بـnoSplash + highlight محفوظ، 1 بـborderRadius/splashColor، 1 بـborderRadius)؛ سطح كارت شبه شفاف واحد→glassSurface(18)؛ باقي BoxDecoration مستثنى بسبب الحالة/الورق/الهوية |
| lib/screens/module_screen.dart | منفّذة هيكلياً (بدون تحقق بصري) | 9 تفاعلي→NxPressable (ripple وsplashColor وhighlightColor محفوظين)؛ BoxDecoration مستثنى بسبب الحالة/الهوية؛ GlassCard (2) عبر الـwrapper |
| lib/screens/bible_screen.dart | منفّذة (هيكلياً، بدون تحقق بصري) | 11 تفاعلي→NxPressable، 3 أسطح→glassSurface، الكارت القديم GlassCard مربوط بـNxGlassCard |
| الشاشة | الحالة | ملاحظات |
|---|---|---|
| lib/screens/reader_screen.dart | شبه مكتمل (راجع قسم reader) | 12 من 15 عنصر تفاعلي اتحولوا لـNxPressable (commit 63cfa4e)؛ 3 مبقوش (سحب، ضغط طويل، حاجز)؛ BoxDecoration (27) لسه؛ كروت (3) لسه |

## تصنيف عناصر reader_screen.dart (15)
| السطر | الوظيفة | التصنيف | الإجراء المقترح |
|---|---|---|---|
| 399 | اختيار قارئ في شيت | اختيار | شكل كارت زجاجي |
| 648 | اختيار/تحديد آية (ضغط طويل) | تحكم مخصص | يبقى |
| 1109 | زر "المتابعة" للآية النشطة | زر | NxButton (يحتاج مراجعة الـchild) |
| 1182 | زر خيارات القراءة العائم | زر | NxGlassIconButton/NxButton (يحتاج مراجعة) |
| 1419 | سحب المشغل | تحكم مخصص | يبقى |
| 1448 | زر تشغيل/إيقاف (حلقة تقدم) | تحكم مخصص | يبقى مع تغليف زجاجي |
| 1523 | اختيار القارئ من المشغل | اختيار/زر | مراجعة |
| 1589 | زر تشغيل/إيقاف كبير | تحكم مخصص | يبقى مع تغليف زجاجي |
| 1829 | عنصر في شريط الأدوات | زر | مراجعة |
| 1918 | اختيار خط | اختيار | شكل كارت |
| 2982 | اختيار (chip) | اختيار | شكل كارت |
| 3245 | زر مفعّل/معطّل | زر | NxButton (يحتاج مراجعة) |
| 3363 | اختيار (كارت) | اختيار | شكل كارت |
| 3630 | اختيار وزن الخط | اختيار | شكل كارت |
| 3848 | حاجز إغلاق | حاجز | يبقى |

## المتبقي
- 79 GestureDetector/InkWell في كل الشاشات المتصلة (reader: 15).
- 221 BoxDecoration (لم تصنّف بعد).
- NxGlassCard (21)، GlassPanel (4)، NxGlassSheet (4)، BackdropFilter (17).
- الشاشات الـ39: 0 مكتملة.

## الاختبارات
- flutter analyze / test / build: لم تُشغّل (Flutter SDK غير متاح في البيئة).

## سجل التنفيذ
- 067727f: ملف التقدم والتصنيف.
- 63cfa4e: NxPressable (حركة ضغط بنفس منحنى NxButton، بدون فرض شكل) + تطبيقه على 12 عنصر في reader_screen.dart.

## reader_screen.dart — تفصيل
- BoxDecoration (27): 4 اتحولوا لـRefGlass.glassSurface (أسطح الكروت والزر العائم: 1196، 2635، 2702، 2858). الـ23 الباقيين **مش** كروت زجاجية، وسبب الإبقاء لكل واحد:
  - صور/إطارات دائرية وتدرجات ألوان (417، 1459، 2575): محتوى مرئي أو زر تشغيل بتدرج هوية.
  - حلقات تقدم وحالات مختار وخطوط تمييز الآيات (1411، 1840، 1926، 2140، 2152، 2160، 2171، 2986، 3250، 3367، 3643): حالة اختيار لونية ماينفعش تتغير لسطح شفاف.
  - أيقونات دائرية صغيرة وسوتش ألوان (2254، 2271، 2404، 2414، 2443، 2544، 2648، 2715): عناصر أيقونة، والزجاج عليها يفقد الوضوح.
- GlassPanel (2): اتحولوا لـNxGlassCard (شريطين أدوات التحديد وألوان التمييز)، بنفس radius (34) وpadding وchild.
- BackdropFilter (1186): الزر العائم، وده زجاج شغال بالفعل بـSigma 14 ومعاه سطح glassSurface.
- التحويلات الـ12 لـNxPressable: مراجعة الخصائص (onTap وchild وbehavior فقط). GestureDetector للسحب (1419) والضغط الطويل (649) والحاجز (3847) فضلت كما هي.
- الكروت الفعلية: NxGlassCard (CodePen: فيل زجاجي + حد Cyan/Blue). التدرّج على النص (textEffect) لسه مقفول، لأن الشريطين دول مش فيهم نص مستقل.

## توحيد GlassCard (مشترك لكل الشاشات)
- `GlassCard` في lib/widgets.dart اتحول لـwrapper على `NxGlassCard` بنفس الـconstructor، فـ42 استخدام في 15 ملف بقوا يستخدموا تصميم CodePen.
- التأثير: كل الكروت اللي كانت GlassCard بتتغير شكلها مرة واحدة (حد Cyan/Blue بدل الأبيض، وblur frosted). لازم مراجعة بصرية على الجهاز.
- strength / fill / edge / gloss ما بقوش بيأثروا على الشكل.

## bible_screen.dart — الباقي والاستثناءات
- BoxDecoration متبقي بقصد: تدرجات هوية لكروت الأسفار (violet/indigo/royal/cyan)، حلقات الفصول بحالة صوت (بتدرج)، تمييز الفصل المختار، خطوط فاصلة، زوايا شفافة بحدود فقط (L173، L394)، ألوان حالة (amber للصوت، cyan للتحديد).
- استثناء الإصدار: الأيقونات الدائرية والحلقات لا يناسبها سطح زجاجي شفاف بدون فقدان الوضوح.

## مراجعة التغيير العام لـGlassCard (كيف تأثرت الاستخدامات)
- **العدد الفعلي:** 41 استدعاء حقيقي في 15 ملف (السابق كان 42 لأنه كان بيحسب تعريف الـconstructor كمان).
- **padding:** 40 استدعاء بقيمة صريحة، و1 بالافتراضي (16) — NxGlassCard بيستخدم نفس الافتراضي.
- **radius:** 25 استدعاء بقيمة صريحة (Nx.rCard/rCardBig/24/22/20/18/...)، والباقي بالافتراضي (RefGlass.radius = 25) — نفس القيمة.
- **strength:** 22 استدعاء بقيم بين 0.42 و0.65. الكلاس القديم كان بيستخدمه كمضاعف للتمويه. **تم إصلاحه**: NxGlassCard بقى بيدعم strength في sigmaX وsigmaY معاً، والـwrapper بيمرره.
- **fill:** 3 استدعاءات (agpeya_screen). **تم إصلاحه**: NxGlassCard بقى يمرر fill للتدرج (fillGradient(scale)).
- **edge / gloss:** ما فيش أي استدعاء بيبعتهم، فمفيش أثر.
- **constraints:** ما فيش أي استدعاء بيحدد حجم أو constraints مباشرة؛ الحجم بيجي من الـparent (Expanded/Column/Row) وده ما اتغيرش.
- **Layout وClipping:** الهيكل القديم: DecoratedBox → ClipRRect → BackdropFilter → Stack → Padding. الهيكل الجديد: Container(shadow) → ClipRRect → BackdropFilter → Stack → Padding. الحجم = حجم الـchild في الحالتين.
- **الفروق المتبقية (مقصودة):** الحافة بتدرج Cyan+Blue بدل Cyan بس؛ الظل Nx.glassShadow (0.35 / blur 30 / offset 10) بدل (0.38 / blur 28 / offset 12)؛ الـBackdropFilter بيتعمل في كل كارت، وده ممكن يكون ثقيل داخل القوائم الطويلة — يحتاج اختبار أداء على الجهاز.

## مراجعة NxPressable (إزالة borderRadius / splashFactory)
- **الخطر:** التحويل من InkWell لـNxPressable كان بيفقد الـripple.
- **الإصلاح:** NxPressable بقى بيقبل `borderRadius`؛ لو متحدد بيستخدم InkWell داخلياً (نفس الـsplash ونفس الـradius).
- **التطبيق:** bible_screen: 4 مواقع (كانت InkWell) رجعت لها الـradius. reader_screen: موقع واحد (شريط المشغل 1523) رجع له الـradius (10).
- **الموقع اللي كان NoSplash (reader 1109):** ما اتغيّرش، لأنه أصلاً بدون ripple.
- **ملحوظة:** مواقع الـInkWell بتحتاج Material ancestor، وده كان موجود أصلاً في نفس المكان.

## حصر bible_screen.dart النهائي
- تفاعلي: 11 عنصر → NxPressable (4 منهم بـripple بالـradius الأصلي، 7 بدون ripple كانوا GestureDetector في الأصل).
- GestureDetector / InkWell متبقي: 0.
- BoxDecoration: 3 أسطح زجاجية (glassSurface)، والباقي (19 - 3) مستثنى بقصد: تدرجات هوية الأسفار، حلقات الفصول بحالة الصوت، تمييز الفصل المختار، خطوط فاصلة، حدود بدون تعبئة، ألوان حالة (amber/cyan).
- GlassCard: 41 استدعاء كلها بتمر من NxGlassCard (مع strength وfill).

## الحالة الحالية
- الشاشات المنتهية هيكلياً: reader_screen، bible_screen.
- الشاشات المتبقية: module_screen وباقي الـ37 شاشة.
- **لم يتم أي تحقق بصري أو تشغيلي.** Flutter SDK غير متاح؛ التحقق كان فحص أقواس وفحص أسماء ومراجعة الكود.

## module_screen.dart — تفصيل
- **تحويل (9):** InkWell→NxPressable في: 75 (صف الوحدة، radius 18 + splashColor + highlightColor)، 193 (قراءات اليوم)، 1078 (السابق/التالي)، 1359 (زر التسميع)، 1427 (أكورديون الأجزاء مع key)؛ GestureDetector→NxPressable في: 637 و656 (زرّي 52px للتحميل/التشغيل)، 1266 (كتلة نص)، 1587 (تبويب القسم).
- **الخصائص المحفوظة:** borderRadius وsplashColor وhighlightColor وkey وbehavior، و`onTap` كما هو في كل موقع.
- **GlassCard (2):** 158 (strength 0.65) و236 (strength 0.55) بيمروا من الـwrapper، فالتمويه والـfill بيفضلوا زي ما هما.
- **BoxDecoration (16) المستثنى وأسبابه:**
  - أشرطة/خطوط تمييز (262، 314، 1158، 1444، 1520، 1579، 1592، 224): accent bars أو حدود، مش أسطح.
  - حالة التشغيل/التحديد اللونية (1272، 1450، 1474، 1530): لون الحالة الحي (cyan) لازم يبقى واضح، والزجاج الشفاف بيقلّله.
  - أيقونة الصف (167): تنسيق أيقونة صغيرة بخلفية tint.
  - أشرطة الأدوات السفلية (555، 832، 1030): خلفية داكنة صلبة عشان أزرار التشغيل تفضل واضحة فوق المحتوى. (1030 كان شفاف 0.94؛ لو عايز يتحول لزجاج لازم نقرر على الجهاز.)
- **الأداء:** NxPressable بيستخدم InkWell فقط لو فيه borderRadius، وده نفس اللي كان على الـInkWell الأصلي، فمفيش تكلفة إضافية غير اللي موجودة.
- **الخطوة التالية:** `psalmody_screen.dart` (7 تفاعلي و11 BoxDecoration و5 كروت).

## psalmody_screen.dart — تفصيل
- **InkWell→NxPressable (7):** 337، 452، 495، 597، 993 (صفوف الترانيم بـNoSplash + highlight 0.03 محفوظ)؛ 652 (كارت مع borderRadius 18 وsplashColor)؛ 938 (زر بـborderRadius 14).
- **NxPressable اتوسّع:** `noSplash` (بيستخدم InkWell بـNoSplash)، و`_useInk` بيشتغل لو فيه أي خاصية InkWell (radius/splash/highlight/noSplash)، فالـripple والـhighlight الأصليين محفوظين.
- **سطح كارت زجاجي (1):** 658 (navy .55 + حد أبيض .10 + radius 18) → glassSurface(18).
- **BoxDecoration مستثنى (وأسباب):**
  - 884: navy .62 + حد سماوي .35: الحد السماوي دلالة تمييز مش سطح محايد.
  - 943: حالة on/off (.62 / .3): الشفافية هي الحالة نفسها، والزجاج يطمسها.
  - 795: سطح الورق (_paper) للنص: هوية القراءة الورقية وقابلية القراءة.
  - 677: تدرج تعتيم فوق الصورة (scrim): لازم يفضل معتم.
  - 342/457/500/602/998: حدود سفلية للصفوف، و428: شريط تمييز: تفاصيل مش أسطح.
- **ملاحظة:** الأسطح شبه الشفافة (884، 943) اتراجعت بوعي؛ لو عايز الـ884 يبقى زجاج، لازم نحدد هل الحد السماوي يفضل (يمكن بـglassSurface مع edge مخصص).
- **الخطوة التالية:** باقي الشاشات بالترتيب: `about_screen` و`settings_screen` و`home_screen` (newui/home.dart) و`search_screen` و`bookmarks_screen` و`agpeya_screen` ثم الباقي.

## about_screen.dart و settings_screen.dart و newui/home.dart
- **about:** كل الكروت GlassCard (41 استخدام المشترك)، والشارتين السماويتين اتحولوا لـglassSurface مع الاحتفاظ بالحد السماوي. ده تطبيق عملي للملاحظة: الحد السماوي مش سبب لاستثناء السطح.
- **settings:** كارت واحد عبر الـwrapper. أي عنصر تفاعلي هنا من نوع Material (Switch / ListTile) ما اتعدّلش لأنه مش ضمن الأنماط المستهدفة (GestureDetector / InkWell / IconButton / Material buttons). ده نقطة لازم تتحقق منها قبل الاعتماد.
- **home:** الكروت كلها NxGlassCard بالفعل؛ الخلفية المتدرجة والصورة لا تنطبق عليها الزجاجية (بتشكّل الخلفية وغلاف الكتاب).
- **تحذير:** مفيش تحقق بصري لأي من الثلاث شاشات.

## الخطوة التالية
- `search_screen.dart` (1 تفاعلي، 1 BoxDecoration، 1 كارت)، ثم `bookmarks_screen.dart`، ثم `agpeya_screen.dart`، وبعدين باقي الشاشات حسب الترتيب في الـbacklog.

## ملاحظة مراجعة مفتوحة (settings_screen.dart)
- **Switch و ListTile** في settings_screen.dart **تحتاج مراجعة بصرية ووظيفية** قبل الاعتماد. التغطية بالمكونات المشتركة (GlassCard) لا تعني اكتمال مراجعتها: الـSwitch والـListTile (Material) ما اتعدّلوش ولم يتم التحقق من شكلهم داخل الكارت الزجاجي الجديد.

## الفرق بين الحالات في التوثيق
- **تعديل مباشر:** تم تحويل عنصر أو سطح في الملف نفسه.
- **تغطية بالمكونات المشتركة:** الملف يستخدم مكوناً معدّلاً (GlassCard / NxGlassCard / NxPressable) بدون تعديل مباشر فيه.
- **مراجعة فعلية:** تم التحقق بصرياً ووظيفياً على الجهاز. لم يتم أي منها بعد لأي شاشة.

## search_screen.dart
- **تعديل مباشر:** نتيجة البحث GestureDetector→NxPressable (ينقل إلى ReaderScreen، نفس onTap)؛ البادج السماوي (radius 12) → glassSurface مع حد سماوي 0.22.
- **تغطية بالمكونات المشتركة:** 3 GlassCard (strength 0.42 وغيره محفوظ) وNxGlassIconButton لزر المسح.
- **مراجعة فعلية:** لم تتم بعد.

## bookmarks_screen.dart
- **تعديل مباشر:** InkWell→NxPressable (نفس borderRadius 19 وonTap)؛ الأسطح السماوية (دائرة، radius 15، 13، 10) → glassCircle / glassSurface بحد سماوي محفوظ.
- **ملاحظة:** شارة "فتح" (radius 10) كانت تعبئة سماوية بدون حد؛ اتحولت لزجاج بحد سماوي 0.3 (أوضح من الأصل). الشكل الأساسي محفوظ، التعبئة السماوية اتشالت.
- **تغطية بالمكونات المشتركة:** 3 GlassCard عبر الـwrapper.
- **مراجعة فعلية:** لم تتم بعد.

## agpeya_screen.dart
- **تعديل مباشر:** InkWell→NxPressable (borderRadius 18)، GestureDetector→NxPressable (زر التشغيل). سطحين سماويين (17، 100) → glassSurface بحد سماوي. دائرتين navy الحالة → تعبئة زجاجية، والحد (لونه وعرضه) والظل محفوظين.
- **تغطية بالمكونات المشتركة:** GlassCard (5 استخدامات بقيم strength و fill، بتمر من الـwrapper)، NxGlassIconButton (التحميل/التشغيل/الرجوع/مسح البحث).
- **مستثنى:** نقط وأشرطة cyan صلبة (حدث/مؤشر/accent) وتبديل النقطة الرمادية (fg .35) — عناصر دلالية صغيرة، الزجاج عليها ما بيضيفش.
- **مراجعة فعلية:** لم تتم بعد. الدائرتين الـnavy محتاجين تحقق بصري لأن التعبئة الزجاجية بتتغير ممكن تقلل تباين مؤشر "الآن".


## مراجعة اتساق المكونات المشتركة (Liquid Glass)
| المكون | الطبقات | الاستخدام الصحيح |
|---|---|---|
| NxGlassCard (و GlassCard عبره) | blur (sigma × strength) + تعبئة متدرجة + حد مزدوج Cyan/Blue + ظل | كل الكروت والألواح الكبيرة |
| NxButton / NxGlassIconButton / NxPressable pill | شكل pill + rim + gloss + ظل ناعم + حركة ضغط | الأزرار (scale 0.975، tilt 25° للـpill) |
| NxPressable (غلاف تفاعل) | حركة ضغط فقط، بدون طبقة بصرية | أي عنصر تفاعلي مخصص يحتاج حركة بدون تغيير شكله |
| glassSurface / glassCircle | تعبئة متدرجة + حد 1px، **بدون blur وبدون الحد المزدوج** | شارات صغيرة وشرائح ودوائر أيقونات فقط |

**الفجوة المكتشفة:** glassSurface/glassCircle أخف من NxGlassCard، فهم مش نفس نظام Liquid Glass بالكامل. استخدامهم على أسطح كبيرة (زي أشرطة الأدوات في القارئ وأسطح الأجبية شبه الشفافة) بيخليها تفقد العمق والـblur. ده مش مشكلة في الشارات الصغيرة (28-36px)، لكن على الأسطح الكبيرة لازم تتحول لـNxGlassCard أو يتضاف لها طبقة blur بغلاف.

**مواقع محتاجة متابعة بسبب الفجوة (أسطح كبيرة نسبياً بـglassSurface):**
- reader_screen: زرّ الخيارات العائم (1196)، وأشرطة التحديد والألوان (2635، 2702، 2858: الأولين اتحولوا لـNxGlassCard، والتالت glassSurface).
- bible_screen: 209، 1454، 1652 (صفوف الكتب بتعبئة شفافة).
- psalmody_screen: 658 (كارت شبه شفاف).

**الخطوة:** قبل أي استخدام جديد لـglassSurface على سطح بعرض أكبر من ~120px، لازم نقرر: NxGlassCard، ولا نضيف blur.

## تحقق بصري وتشغيلي
- لم يتم أي تحقق بصري أو تشغيلي على الجهاز لأي شاشة. Flutter SDK غير متاح.


## مجموعة الشاشات الصغيرة (coptic / home_cards / plan / setup)
### تعديل مباشر (تم فعلاً)
- **coptic_screens:** InkWell (السنكسار، صف التذكار) → NxPressable مع ripple (كان بدون borderRadius، فالتموج الافتراضي محفوظ).
- **home_cards_screen:** InkWell (radius 18) → NxPressable.
- **plan_screen:** GestureDetector (كتلة الخطة) → NxPressable.
- **setup_screen:** GestureDetector (صف الاختيار في الشيت) → NxPressable.
- **module_screen (تصحيح):** 3 مواقع كانت InkWell بدون borderRadius (193، 1078، 1427) رجع لها التموج الافتراضي بـripple: true، لأن التحويل الأول شاله.
- **widgets.dart (NxPressable):** أضيف خيار `ripple` صريح.

### تغطية بالمكونات المشتركة (بدون تعديل مباشر)
- plan_screen: GlassCard (5 استخدامات) عبر الـwrapper، وPressScale (من widgets) لصفوف الخطة.
- setup_screen: GlassCard (2)، PressScale (صفوف الكروت والـambient)، زر التحديد.
- home_cards_screen: كروت بـ_cardDecoration (تعبئة بيضاء 0.05 بحد) مش مُعدّلة بعد.

### لم تتم مراجعته (بعد)
- **BoxDecorations متبقية:**
  - plan_screen: 44، 55، 210 (حالة الإنجاز والتحديد: لازم تتراجع قبل أي تحويل)، 
  - setup_screen: 201، 214 (خلفيات الشيت)، 388 (صورة الخلفية)، 407 (دائرة سماوية صلبة للاختيار)، 590 (حالة التفعيل)، 
  - home_cards_screen: 115، 196 (_cardDecoration)، 69 (شريط)، 181 (زر تشغيل سماوي صلب).
  - coptic_screens: 17، 91، 135، 150 (حدود سفلية للصفوف).
- **Switch / ListTile** في settings_screen: لم تُراجع (كما هو مسجل).
- **تحقق بصري وتشغيلي:** لا شيء منه تم. Flutter SDK غير متاح.

### حالة الشاشات المجمّعة
- معدّلة مباشرة: coptic، home_cards، plan، setup (جزئياً: التفاعل فقط).
- الـBoxDecorations في الأربعة: لم تُصنَّف نهائياً بعد.


## الأولوية 1: أسطح glassSurface/glassCircle الكبيرة (تمت معالجتها)
- **تحويل لـNxGlassCard (blur + rim + ظل):** psalmody 658؛ bible 210 و1446؛ reader 2615 و2671 و2816. نفس الـradius والـpadding والـchild، والأبعاد ما اتغيرتش.
- **bible 1636 (صف بارتفاع ثابت):** اتلف بـSizedBox(height: _rowH) + NxGlassCard، الارتفاع محفوظ.
- **reader 1197 (الزر العائم):** اتسابه كما هو: عنده BackdropFilter فالـblur موجود، والـglassSurface مضيف التعبئة والحد. مفيش rim على الزر ده (الشكل محفوظ).
- **الشارات الصغيرة (≤60px) اتسابت على glassSurface/glassCircle:** bookmarks، agpeya (شريحة الآن)، search، about. blur على الدوائر الصغيرة مش بيفرق، وده قرار مقصود.
- **glass_demo.dart:** ملف تجريبي غير متصل، اتسابه.

## إصلاح bug مكتشف (build)
- **reader_screen.dart:** كان بيستخدم NxGlassCard من غير import (الـimport اتحدد بـNxPressable من قبل فما اتضافش). **اتصلح.**
- **agpeya_screen.dart:** كان بيستخدم NxPressable من غير import. **اتصلح.**
- **فحص شامل:** كل ملف في lib بيستخدم NxGlassCard / NxPressable / NxGlassIconButton / NxIconButton / RefGlass عنده import يغطيه (بمسار نسبي صح). ملفات lib/newui بتستورد 'widgets.dart' نسبياً وده صح.

## الأولوية 2: اتساق المكونات الأربعة
- NxGlassCard: الكروت والألواح الكبيرة. blur + rim مزدوج + ظل.
- NxButton / NxGlassIconButton: أزرار pill/دائرية بنفس الـrim والـgloss.
- NxPressable: حركة ضغط + (اختياري) InkWell للتموج والـsplash/highlight/borderRadius.
- glassSurface / glassCircle: تعبئة + حد 1px للشارات والدوائر الصغيرة فقط.

## الأولوية 3: خيار ripple في NxPressable
- ripple=true بيشغّل InkWell بالتموج الافتراضي. اتطبق على: module (194، 1079، 1428)، coptic (87).
- أي استدعاء بيعمل InkWell الأصلي بخاصية (borderRadius/splashColor/highlightColor/noSplash/ripple) بيدخل مسار InkWell. الباقي GestureDetector بدون تموج.
- **المتبقي للتحقق:** ليه تموج على الجهاز؛ ومش متأكد إن كل موقع اتفحص مقارنة بالـInkWell الأصلي (لأنه مش متحقق بصرياً).

## الأولويات 4 و5: لم تبدأ بعد في هذه الجولة
- BoxDecorations المتبقية في plan / setup / home_cards / coptic: لسه (مسجلة في القسم السابق).
- باقي الشاشات حسب الـbacklog: لسه.
- **نقطة الاستكمال:** ابدأ بـ plan_screen BoxDecorations (44، 55، 210) مع الحفاظ على حالة الإنجاز، ثم setup_screen، ثم home_cards_screen، ثم coptic_screens.


## plan_screen.dart (منفّذة هيكلياً، بدون تحقق بصري)
- **تعديل مباشر:**
  - أيقونة التقويم 48×50 (cyan .11، radius 15، حد cyan .23) → glassSurface(15, edge: cyan .23).
  - شريحة عدد الأيام (cyan .10، radius 11، بدون حد) → glassSurface(11).
- **مستثنى بسبب الحالة:** خلية اليوم 30×30 (`isDone`): التعبئة cyan .22 عند الإنجاز مقابل white .08 للباقي. ده دلالة إنجاز، والزجاج الشفاف بيقلل تمييزها. **لم تتغير.**
- **تغطية بالمكونات المشتركة:** GlassCard عبر الـwrapper (radius 17، 23، وغيرهم).
- **لم يتم التحقق:** بصرياً أو تشغيلياً.


## setup_screen.dart (مراجعة كاملة، بدون تعديل على BoxDecoration)
- L202 تدرج تعتيم فوق صورة الخلفية: **خلفية (scrim)**، مستثنى.
- L215 شارة رأس الشيت (navy 0.8، حد cyan .55، radius 20): **سطح فوق صورة**. سبب الاستثناء: الزجاج الشفاف فوق الصورة يقلل قراءة النص، فيبقى navy شبه صلب للوضوح. ده استثناء بسبب القراءة، مش بسبب الحد السماوي.
- L389 صورة الخلفية المصغرة: **محتوى صورة**، مستثنى.
- L408 نقطة سماوية بتوهج: **حالة اختيار**، مستثنى.
- L591 زر on/off (cyan .22 مقابل white .08): **حالة تفعيل**، مستثنى.
- **المكونات المشتركة:** PressScale للصفوف، وGlassCard للألواح.
- **لم يتم التحقق:** بصرياً أو تشغيلياً.


## home_cards_screen.dart (منفّذة هيكلياً، بدون تحقق بصري)
- L116 شريحة 150×40 (white .06، حد white .10، radius 20): **سطح محتوى** → glassSurface(20, edge: white .10). الحد الأبيض الأصلي محفوظ، والأبعاد ما اتغيرتش.
- L197 `_cardDecoration()` (white .05، حد .10، radius 18): **سطح كارت** مشترك بين موقعين (148، 192) → glassSurface(18, edge: white .10). الـsignature محفوظ (BoxDecoration).
- L70 شريط تمييز سماوي 54×3: **عنصر زخرفي (accent)**، مستثنى.
- L182 زر تشغيل دائري cyan صلب: **زر CTA أساسي**، مستثنى ليفضل واضح كأولوية.
- **المكونات المشتركة:** HomeVerseCard، و_ModuleCard (NxPressable بـborderRadius 18).
- **لم يتم التحقق:** بصرياً أو تشغيلياً.

## coptic_screens.dart (مراجعة كاملة، بدون تعديل على BoxDecoration)
- الـ4 BoxDecorations (17، 91، 135، 150) كلها **حدود سفلية للصفوف** (border bottom فقط): **عناصر فاصلة**، مستثنية.
- التفاعل: NxPressable (87) مع ripple. NxGlassIconButton للتنقل بين الأيام.
- **لم يتم التحقق:** بصرياً أو تشغيلياً.

## ملخص مجموعة الشاشات الأربعة
- plan: تعديل مباشر (3 BoxDecorations؛ حالة الإنجاز مستثناة). setup: مراجعة (5 مستثنيات بالسبب). home_cards: تعديل مباشر (2). coptic: مراجعة (4 فواصل).
- **ما تم تنفيذه فعلاً:** plan، home_cards.
- **ما تم مراجعته ومستثنى بقصد:** setup، coptic، وحالات الإنجاز/الاختيار/التفعيل.
- **لم يتم التحقق من أي منها بصرياً أو تشغيلياً.**


## lib/widgets/prayer_options.dart (تعديل تفاعل فقط، بدون تحقق بصري)
- 3 GestureDetector → NxPressable (خيار الطريقة، خيار الخط، زر الخلفية). بدون ripple لأنهم ما كانوش بيعملوه أصلاً.
- BoxDecorations (61/121/233): **حالات اختيار** (تعبئة وحد أسمك عند الاختيار). مستثناة بالكامل لوضوح الاختيار.
- **لم يتم التحقق:** بصرياً أو تشغيلياً.

## حالة الـbacklog بعد هذه الجولة (الشاشات الكبيرة الـ12 خلصت)
- المتبقي (ملفات بواجهات أو مكونات مشتركة): newui/about، newui/ambient، newui/bible_books، newui/empty، newui/glass_button (1 gesture + 7 deco)، newui/home، newui/sheets (5 gesture + 12 deco + 4 cards)، newui/statistics، newui/tokens، newui/widgets (5 gesture)، screens/library_screen، screens/liturgy_screen، screens/mangalia_screen، screens/settings_panels، screens/settings_screen (كارت واحد فقط + Switch/ListTile مش مراجعين)، screens/splash_screen، lib/widgets.dart (5 gesture + 29 deco + كارت واحد)، widgets/bg_picker، widgets/library_items.
- **نقطة الاستكمال:** `widgets/bg_picker.dart` (3 gesture، 5 deco) ثم `widgets/library_items.dart` ثم `screens/library_screen.dart` ثم `screens/mangalia_screen.dart`، وبعدهم الشيتات `newui/sheets.dart`، ثم `lib/widgets.dart` (ملف مشترك كبير، يتعمل بحذر).


## widgets/bg_picker.dart (تعديل تفاعل، بدون تحقق بصري)
- 3 GestureDetector → NxPressable (خيار الخلفية الشريطي، ومصغرة الصورة، والـswatch الصلب). بدون ripple (ما كانش فيهم أصلاً).
- **مستثنى بسبب الحالة/المحتوى:** حدود الاختيار (2 مقابل 1) والتعبئة السماوية (0.22) في خيار الشريط؛ حد الاختيار على مصغرة الصورة؛ حد الاختيار على الـswatch؛ علامة الصح الصلبة للمختار؛ تدرج التعتيم فوق الكابشن.
- **لم يتم التحقق:** بصرياً أو تشغيلياً.


## widgets/library_items.dart (تعديل مباشر، بدون تحقق بصري)
- **InkWell (53، radius 16) → NxPressable** (rename؛ borderRadius وripple الأصليين محفوظين).
- **InkWell (157، NoSplash + highlight 0.03) → NxPressable(noSplash)**، الـhighlight محفوظ.
- **شريحة الأيقونة (111):** glassSurface(compact ? 9 : 11) بنفس الحد (0.16 / 0.22).
- **كارت محتوى (226):** Container بالـmargin محفوظ جوا NxGlassCard (radius 16، نفس الـpadding). الحد السماوي اتشال، والـrim بتاع NxGlassCard (سماوي+أزرق) بيديله.
- **كارت محتوى (334، حد أبيض .10):** NxGlassCard (radius 16، نفس الـpadding). نفس ملاحظة الـrim.
- **مستثنى بسبب الحالة/المحتوى:** الكارت ذو حالة `on` بتدرج اللمعة (58)، تدرج اللمعة داخل الكارت (94)، الفاصل السفلي (162).
- **المكونات المشتركة اللي بتتأثر:** NxGlassCard وNxPressable وglassSurface بتتشارك بين كل الشاشات، والتعديل ده محدود لـlibrary_items بس.
- **لم يتم التحقق:** بصرياً أو تشغيلياً.

## تحديث الـbacklog
- ✅ widgets/bg_picker.dart (commit b0a7c11)
- ✅ widgets/library_items.dart
- **نقطة الاستكمال التالية:** lib/widgets.dart (ملف مشترك كبير).


## screens/library_screen.dart (تنفيذ فعلي)
- InkWell → NxPressable في 3 مواقع: تبويب المكتبة (50، radius 100) وصفين (159 و192، radius 10). كل الـborderRadius والتموج محفوظين.
- BoxDecoration التبويب (حالة اختيار gold) مستثنى: الحالة لازم تفضل واضحة.
- لم يتم التحقق بصرياً أو تشغيلياً.


## screens/mangalia_screen.dart + newui/sheets.dart (تنفيذ فعلي)
- mangalia: InkWell (radius 20، يلف GlassCard) → NxPressable.
- sheets.dart (ملف مشترك): 5 GestureDetector للاختيارات (خط/خلفية/عائلة الخط/أصوات) → NxPressable. onTap والـchild محفوظين، وحالات الاختيار (الـdecorations) مستثناة. NxGlassSheet (blur 38) سليم.
- **تأثير مشترك:** sheets.dart بيُستخدم في شيتات القراءة والخلفية والأصوات. التعديل rename فقط، من غير تغيير الشكل.
- لم يتم التحقق بصرياً أو تشغيلياً.


## lib/widgets.dart (ملف مشترك كبير): جزء منفّذ + جزء مؤجّل بسبب الاستخدام المشترك
### منفّذ فعلاً
- 3 GestureDetector → NxPressable (سطر 75 الكارت المحاط بالـBackdrop، 509 تنقّل فيديو-التشخيص، 564 اختيار بـbehavior).
- 2 InkWell → NxPressable (سطر 1000 بـNoSplash وhighlight محفوظ = noSplash، سطر 1297 بـborderRadius).
- import: `NxPressable` اتضاف لـ`show` في سطر استيراد newui/widgets.dart.
- الأقواس متوازنة. لم يتم التحقق بصرياً أو تشغيلياً.

### مؤجّل: ودجيت الزجاج القديمة داخل lib/widgets.dart (تعديل مشترك حساس)
| الودجت | BackdropFilter sigma | الاستخدامات | ملاحظة |
|---|---|---|---|
| GlassButton (79) | 12 | 2 (home_screen) | يحتاج توحيد مع NxButton |
| GlassSheet (269) | 16 | 8 في 4 ملفات (commentary، module، reader، prayer_options) | **شيتات مستخدمة في شاشات خلصت**، لازم wrapper بنفس الـAPI |
| LiquidGlass (723) | 16 | 0 | غير مستخدم (dead code) |
| LiquidGlassConic (855) | 14 | 3 (home_v2، home_cards) | home_cards خلص |
| GlassLens (1016) | 2 | 3 (module، reader) | شاشات خلصت |
| GlassIconButton (1293) | 8 | 2 (bookmarks، plan) | يستخدم NxPressable بالفعل، محتاج توحيد الـBlur مع NxGlassIconButton |
- **القرار المطلوب قبل التنفيذ:** إما wrappers تحافظ على الـAPI (آمن)، أو استبدال مباشر (يحتاج تعديل كل استدعاء). سأختار الـwrappers لأن شاشات خلصت بتستخدمها.
- **نقطة الاستكمال:** توحيد GlassSheet وGlassLens كـwrappers على NxGlassCard/glassSurface، مع مراجعة reader وmodule وprayer_options وcommentary.


## تصحيح لسجل settings_screen (مهم)
- **التصحيح:** السجل السابق قال إن Switch و ListTile موجودين في settings_screen. **ده غير دقيق**: settings_screen.dart مفيهوش Switch ولا ListTile، وده اتأكد بالبحث في الكود. الـSwitch/ListTile الفعليين موجودين في: module_screen.dart، video_diag_screen.dart، reader_screen.dart، newui/sheets.dart. دول لازم يتراجعوا بصرياً ووظيفياً (مش مراجعين بعد).
- settings_panels.dart: GestureDetector اختيار الخلفية (256) → NxPressable. الخيارات **غير المختارة** (الثيم 50، الخط 115، الخطوة 163، الزر 341) اتحولت لـ`glassSurface` بنفس الحد الأبيض الأصلي؛ الحالة المختارة (cyan) محفوظة كما هي (تعديل في commit 580aeb9).. التعبئة السوداء .22 (218) فوق شريط: مستثناة لأنها خلفية شريط.

## splash_screen.dart (مراجعة)
- تدرجين (41، 183) فوق صورة وخلفية: **تعتيم وخلفية**، مستثنيين. الشاشة مفيهاش عناصر تفاعلية.

## newui/... و screens/... المتبقية (بعد الجولة)
- GlassSheet (widgets.dart 259): ملف بسيط (child، light، blur 16، تدرج، حد علوي). **قرار:** مش هيتغلّف، لأن شكله هو شكل الشيت المقصود والتغليف بـNxGlassCard هيغيّر حجم الـblur وشكل الحافة في reader وmodule. الـAPI محفوظ بالفعل.
- GlassLens (widgets.dart 965): مركب (caustic، sheen، highlights، innerRim، rimAlpha). **قرار:** مش هيتغلّف، لأنه العدسة الأصلية اللي RefGlass مشتق منها، وتغليفه بـNxGlassCard هيفقد caustic وsheen في reader وmodule.


## جولة الاستكمال الأخيرة (تنفيذ فعلي)
### تعديل فعلي
- lib/glass.dart: PressScale (19 استخدام) → يفوّض لـNxPressable. تقليل الحركة (disableAnimations) محفوظ بمسار GestureDetector بدون تحريك. **تغيير مقصود:** scale من 0.97 إلى 0.975 ومنحنى/مدة موحّدين مع الزر الزجاجي.
- lib/highlights.dart: GestureDetector (صف يفتح القارئ) → NxPressable. onTap والـchild محفوظين.

### تصنيف بدون تعديل (مع السبب)
- newui/glass_button.dart: 5 ColoredBox/BoxDecoration في boards تجريبية (NxGlassButtonPortBoard وغيرها) **غير مستخدمة في أي مكان بالتطبيق** → مستثناة (demo). GestureDetector عند 2069 هو محرك NxButton نفسه → مستثنى. الـfill/rim الداخلية للـNxGlassPill محكومة بالفعل.
- newui/tokens.dart: Nx.screen وscreenDarker = خلفيات تدرج للشاشات (bookmarks، widgets) → مستثناة. Nx.glass(...) مستخدمة في home_screen وsearch_screen بالفعل → موجودة.
- newui/widgets.dart: GestureDetector/InkWell في NxPressable وNxGlassCard وNxIconButton = محرك المكونات → مستثنى.
- newui/home.dart: 2 BoxDecoration: تدرج scrim (110) وصورة أيقونة التطبيق (199) → مستثنيين. الكروت كلها NxGlassCard.
- newui/about.dart: شارة قبل/بعد navy 0.7 فوق الشاشة (226) → مستثناة للقراءة؛ الدوائر والشرائط السماوية (82، 121، 142) عناصر زخرفية.
- newui/statistics.dart: الكروت كلها NxGlassCard؛ الـBoxDecoration المتبقية (113، 206، 309، 371) أشرطة بيانات وتدرجات → مستثناة (بيانات).
- newui/bible_books.dart: الكروت NxGlassCard؛ تدرج (463) خلفية، ومؤشر cyan (516) → مستثنى.
- newui/ambient.dart: نقطة دائرية (37) مؤشر → مستثناة.
- newui/empty.dart: كارت حالة فارغة **زجاجي فعلاً** (BackdropFilter sigma 32 + تدرج + حد) → مكتمل بدون تعديل.
- screens/liturgy_screen.dart: NxGlassIconButton للتنقل (مكتمل سابقاً)، وسطح الورق _paper (354) هوية القراءة → مستثنى.

### الجرد الفعلي بعد هذه الجولة (ملفات متصلة بالتطبيق)
- التفاعلات الخام المتبقية (11 قبل التعديل): 2 تحولوا (highlights، وPressScale). الباقي مستثنى بالوظيفة: محركات المكونات (NxButton وNxGlassPill وNxPressable وNxGlassCard)، والقارئ (تحديد الآيات، سحب المشغل، حاجز الإغلاق).
- **GlassSheet وGlassLens:** بدون تغليف حسب القرار المحسوم (API وVisual Behavior محفوظين).

### لم يتم التحقق
- لا flutter analyze ولا اختبارات ولا Build (Flutter SDK غير متاح). لا مراجعة بصرية على الجهاز.


## إغلاق المرحلة (مراجعة نهائية)
- الجدول الكامل: `docs/final-audit.md` (37 ملف متصل بالتطبيق).
- فحص API ثابت: كل استدعاءات NxPressable (73)، NxGlassCard (72)، NxGlassIconButton (30)، NxButton (12)، PressScale (19)، GlassCard (42): **كل الـparameters المستخدمة مدعومة** في التعريف. الستة اللي ظهرت كـ"unknown" كانت false positives من تعبيرات ternary.
- فحص مراجع: كل `RefGlass.X` و`Nx.X` مستخدم متعرّف.
- PressScale: مسار disableAnimations يستخدم GestureDetector بنفس onTap، ومسار الحركة NxPressable.
- **لم يُشغّل:** flutter analyze / test / build (Flutter SDK غير متاح). فحص الأقواس والـimports والـAPI ثابت فقط.


## حالة الفرع عند التأمين
- الفرع المحلي: `claude/full-glass-redesign-2026-12-10` عند **5e140ac**. الشجرة نظيفة (لا تعديلات غير محفوظة).
- الـremote: نفس الفرع عند `88296391` (أول رفع). الفرق = 27 commit محلي لم يُرفع (لا توجد صلاحية كتابة في البيئة).
- main على remote: `1023676`. لم يُعدّل، لا Merge.
- الرفع: غير ممكن من البيئة (لا توجد بيانات اعتماد: لا GH_TOKEN، لا credential helper، لا gh CLI). ولم يُطلب token داخل المحادثة.
- الـpatches الكاملة (27) في `/mnt/user-data/outputs/push-ready/` للتطبيق على جهاز المستخدم.
- **لم يُشغّل:** flutter pub get، flutter analyze، flutter test، Release Build (Flutter SDK غير متاح).


## مراجعة الإغلاق الأخيرة (فحص ساكن + تعديلات محدودة)
### Switch / ListTile (الملفات الأربعة)
- **reader_screen.dart (3 Switch):** اتضاف لها activeTrackColor وinactiveThumbColor وinactiveTrackColor بنفس ألوان الـSwitch في sheets.dart (cyan/white). الـcallbacks (AppState.setTashkeel / setFocusMode) ما اتغيرتش.
- **video_diag_screen.dart (2 SwitchListTile):** نفس الألوان بـNx.cyan. الـimport لـNx اتضاف.
- **sheets.dart (1 Switch):** كان متسق بالفعل، ما اتغيرش.
- **module_screen.dart (3 ListTile) + reader_screen.dart (2 ListTile للمؤقت):** **مستثنين بالوظيفة**: صفوف قوائم داخل شيتات، ليها تخطيط leading/title/trailing، واستبدالها بـNxPressable هيغيّر التخطيط. تموج Material متسق مع باقي القوائم.

### مراجعة كل التفاعلات الخام في الـ37 (بعد الفحص)
- المتبقي كله له سبب وظيفي: محركات المكونات (NxButton، NxPressable، NxGlassCard، NxGlassIconButton)، وتحديد الآيات (ضغط طويل)، وسحب المشغل، وحاجز الإغلاق في القارئ، وصفوف ListTile في الشيتات.
- لا يوجد IconButton ولا Material buttons متبقية في الـ37 ملف.

### فحص ساكن للـBuild والـAPI
- كل الـshow-lists بتشاور على أسماء معرّفة فعلاً.
- كل رمز مشترك (NxPressable، NxGlassCard، NxGlassIconButton، RefGlass، Nx، NxButton، NoSplash) له import في كل ملف بيستخدمه.
- ما فيش بقايا من refactors سابقة (لا `_down` في PressScale، ولا TweenAnimationBuilder في glass_button).
- نتائج الفحص الثلاثة اتحققت منها: كلها false positives (تعريف بـtypes عامة، ملف غير متصل بالتطبيق، وذكر في تعليق).

### لم يُختبر
- flutter pub get / analyze / test / build: لم تُشغّل (Flutter SDK غير متاح).
- المراجعة البصرية على الجهاز: لم تُعمل.


## تصحيحات مطابقة للملفات الفعلية (قبل الإغلاق)
- **liquid_glass.dart:** تغيّر في الفرع (قيم RefGlass، وglassSurface بحد اختياري edge، وglassCircle، وfillGradient scale). ده المصدر الموحد للقيم.
- **settings_panels.dart:** كانت مكتوب إن حالات الاختيار مستثناة، والتصحيح: الخيارات غير المختارة اتعملت glass، والمختارة cyan زي ما هي (580aeb9).
- **زرار الإعدادات في القارئ** (reader_screen ~2619): بيفتح `SettingsScreen` من `lib/screens/settings_screen.dart`. ده المسار اللي كان لسه بشكله القديم؛ شاشة الإعدادات نفسها مغطّاة بـGlassCard/NxPressable/BgBackdrop، والعناصر اللي بتتعرض جواها هي اللوحات.
- **قايمة "المتبقي" القديمة** (قبل قسم الإغلاق) متجاوزة: الشاشات اللي فيها (about، ambient، bible_books، empty، home، statistics، splash، tokens) اتراجعت وقررنا إنها تتسيب بسبب موثق، وفي قسم الإغلاق.
- **glass_demo.dart:** مش متصل بالتطبيق، ومش معدّل.


## نطاق التنفيذ النهائي (مُثبَت من الكود)
- **نقطة الدخول الحية:** main.dart ← `_Boot` ← `NxHomeScreen` (newui/home.dart)، بدون routes ولا onGenerateRoute.
- **المسار الحي:** NxHomeScreen ← NxBibleBooksScreen (newui/bible_books.dart) ← ReaderScreen.
- **خارج النطاق (غير مبنية في أي مسار حي):**
  - `screens/bible_screen.dart` (`BibleScreen`): مبني فقط من home_screen.dart وhome_dir_* وهي غير مبنية. (`LibraryScreen` يتبني من داخله فقط.)
  - `screens/library_screen.dart` (`LibraryScreen`): مبني فقط من bible_screen.dart.
  - `screens/home_cards_screen.dart` (`HomeCardsScreen`): مبني فقط من home_v2_screen وhome_dir_*. الاستخدام الحي الوحيد هو الدالة الـstatic `HomeCardsScreen.todaysVerse()` (في mangalia_screen وlibrary_items)، وده نداء دالة مش بناء شاشة.
- **المعيار:** الملفات اللي بتتعرف بالـimport من main.dart مش بالضرورة مبنية؛ المعيار هو الـconstructor الفعلي في مسار حي.
- **المتبقي خارج التحقق على الجهاز:** `flutter analyze` و`test` و`build` والمراجعة البصرية.
