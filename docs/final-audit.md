# جدول التغطية النهائي — Liquid Glass Redesign

النطاق: الملفات المتصلة بالتطبيق فعلياً (من main.dart)، 
العدد: 37 ملف فيه عناصر واجهة. الحالة: **C** = متغيّر على الفرع، **-** = غير متغيّر (مغطى أو لا يحتاج تغيير).

| الملف | الحالة | تفاعل خام متبقي | BoxDecoration متبقي | المكونات المشتركة المستخدمة | الاستثناء / الملاحظة |
|---|---|---|---|---|---|
| lib/newui/about.dart | - | 0 | 4 | NxGlassCard×3 | شارة قبل/بعد navy .7 فوق الشاشة (قراءة)؛ نقاط وشرائط سماوية زخرفية؛ الكروت NxGlassCard |
| lib/newui/about_content.dart | - | 0 | 0 | — | نص فقط، لا أسطح |
| lib/newui/ambient.dart | - | 0 | 1 | — | نقطة مؤشر دائرية (حالة) |
| lib/newui/bible_books.dart | - | 0 | 2 | NxGlassCard×2, NxButton×2, PressScale×2 | تدرج خلفية؛ مؤشر cyan؛ الكروت NxGlassCard، والـPressScale صار NxPressable |
| lib/newui/empty.dart | - | 0 | 1 | BackdropFilter×1 | كارت حالة فارغة زجاجي فعلاً (BackdropFilter 32 + تدرج + حد) — مكتمل بدون تعديل |
| lib/newui/glass_button.dart | C | 1 | 7 | NxButton×1, BackdropFilter×3 | محرك NxButton (GestureDetector 2069)؛ 5 boards تجريبية غير مستخدمة بالتطبيق (demo)؛ BackdropFilter داخل NxGlassPill |
| lib/newui/home.dart | - | 0 | 2 | NxGlassCard×4 | تدرج scrim خلفية؛ صورة أيقونة التطبيق؛ الكروت NxGlassCard |
| lib/newui/settings_screen.dart | - | 0 | 0 | NxGlassCard×4 | الكروت NxGlassCard؛ لا تفاعلات خام. Switch/ListTile غير موجودين هنا |
| lib/newui/sheets.dart | C | 0 | 12 | NxPressable×5, NxGlassSheet×4, BackdropFilter×1 | الشيتات NxGlassSheet (blur 38) — API محفوظ؛ الاختيارات NxPressable؛ حالات الاختيار مستثناة |
| lib/newui/statistics.dart | - | 0 | 4 | NxGlassCard×7 | أشرطة بيانات؛ الكروت NxGlassCard |
| lib/newui/tokens.dart | - | 0 | 4 | — | خلفيات الشاشات Nx.screen/screenDarker؛ Nx.glass() مستخدم في home_screen وsearch_screen |
| lib/newui/widgets.dart | C | 5 | 6 | NxPressable×1, NxGlassCard×1, NxGlassIconButton×1, NxButton×1, BackdropFilter×3 | محرك المكونات (NxPressable/NxGlassCard/NxGlassIconButton) — التفاعلات الخام هي المحرك نفسه |
| lib/screens/about_screen.dart | C | 0 | 1 | GlassCard×3, glassSurface×2 | 3 GlassCard عبر الـwrapper؛ شارتين سماويتين → glassSurface بحد سماوي |
| lib/screens/agpeya_screen.dart | C | 0 | 6 | NxPressable×2, NxGlassIconButton×5, GlassCard×4, glassSurface×2 | دائرتي الحالة navy صلب (وضوح الحالة)؛ نقط وشرائط cyan دلالية |
| lib/screens/bible_screen.dart | C | 0 | 16 | NxPressable×11, NxGlassCard×3, GlassCard×5 | 16 BoxDecoration: تدرجات هوية الأسفار، حلقات الصوت، تمييز الفصل، فواصل، حدود بدون تعبئة |
| lib/screens/bookmarks_screen.dart | C | 0 | 1 | NxPressable×1, GlassCard×3, glassSurface×3, glassCircle×1 | بادج الترتيب الأيقوني؛ حدود سماوية محفوظة |
| lib/screens/coptic_screens.dart | C | 0 | 4 | NxPressable×1, NxGlassIconButton×2 | حدود سفلية للصفوف (فواصل) |
| lib/screens/daily_readings_screen.dart | - | 0 | 0 | — | لا أسطح أو تفاعلات خام في الكود الحالي |
| lib/screens/home_cards_screen.dart | C | 0 | 2 | NxPressable×1, glassSurface×2 | شريط تمييز؛ زر تشغيل CTA صلب؛ _cardDecoration → glassSurface |
| lib/screens/library_screen.dart | C | 0 | 1 | NxPressable×3 | تبويب الاختيار gold (حالة) مستثنى؛ الصفوف NxPressable |
| lib/screens/liturgy_screen.dart | C | 0 | 1 | NxGlassIconButton×1 | سطح الورق _paper (هوية القراءة) |
| lib/screens/mangalia_screen.dart | C | 0 | 4 | NxPressable×1, GlassCard×2 | كروت GlassCard عبر الـwrapper؛ InkWell→NxPressable |
| lib/screens/module_screen.dart | C | 0 | 16 | NxPressable×9, NxGlassIconButton×4, NxButton×5, GlassCard×2, GlassSheet×1, GlassLens×1 | 16 BoxDecoration: أشرطة وحدود، حالات تشغيل/تحديد، أشرطة أدوات داكنة للوضوح |
| lib/screens/nx_port_button.dart | - | 0 | 0 | NxButton×1 | زر NxButton (مكتمل) |
| lib/screens/plan_screen.dart | C | 0 | 1 | NxPressable×1, PressScale×1, GlassCard×5, glassSurface×2 | حالة الإنجاز (خلية اليوم) مستثناة؛ البادجين → glassSurface |
| lib/screens/psalmody_screen.dart | C | 0 | 10 | NxPressable×7, NxGlassCard×1 | حالات on/off، ورق، scrim فوق الصورة؛ الصفوف NxPressable |
| lib/screens/reader_screen.dart | C | 3 | 23 | NxPressable×12, NxGlassCard×5, NxGlassIconButton×13, PressScale×6, GlassCard×2, glassSurface×1, GlassSheet×5, GlassLens×1, BackdropFilter×1 | 3 GestureDetector: تحديد الآيات (ضغط طويل)، سحب المشغل، حاجز إغلاق — وظيفية؛ 23 BoxDecoration مستثناة بالحالة/الهوية/الصور |
| lib/screens/search_screen.dart | C | 0 | 0 | NxPressable×1, NxGlassIconButton×1, GlassCard×3, glassSurface×1 | بادج سماوي → glassSurface بحد سماوي |
| lib/screens/settings_panels.dart | C | 0 | 6 | NxPressable×1, PressScale×4 | حالات اختيار (50/115/163/341)، خلفية شريط (218) |
| lib/screens/settings_screen.dart | - | 0 | 0 | PressScale×1, GlassCard×1 | PressScale واحد (مُوحّد) + GlassCard واحد |
| lib/screens/setup_screen.dart | C | 0 | 5 | NxPressable×1, PressScale×2, GlassCard×2 | تدرج scrim؛ شارة فوق الصورة (قراءة)؛ صورة خلفية؛ حالات اختيار/تفعيل |
| lib/screens/splash_screen.dart | - | 0 | 2 | — | تدرجات تعتيم فوق الصورة وخلفية (لا عناصر تفاعلية) |
| lib/screens/video_diag_screen.dart | C | 0 | 0 | NxButton×2 | أزرار NxButton (مكتمل) |
| lib/widgets.dart | C | 0 | 29 | NxPressable×5, NxGlassCard×1, NxGlassIconButton×1, GlassCard×1, GlassSheet×1, GlassLens×2, BackdropFilter×6 | GlassSheet وGlassLens كما هما (قرار محسوم: API وVisual محفوظين)؛ BackdropFilter داخل الودجيتات المحفوظة؛ GestureDetector الخاص بالـVideo diag وصف الاختيار صار NxPressable |
| lib/widgets/bg_picker.dart | C | 0 | 5 | NxPressable×3 | حالات اختيار الخلفية (حدود، علامة صح، swatches) مستثناة؛ التفاعل NxPressable |
| lib/widgets/library_items.dart | C | 0 | 3 | NxPressable×2, NxGlassCard×2, glassSurface×1, BackdropFilter×1 | حالة on مع لمعة؛ فواصل؛ الكروت NxGlassCard (margin محفوظ خارجه) |
| lib/widgets/prayer_options.dart | C | 0 | 3 | NxPressable×3, NxGlassIconButton×2, GlassSheet×1 | حالات اختيار الطريقة/الخط/الخلفية مستثناة؛ التفاعل NxPressable |

## ملاحظات على التكرار (ملفات غير متصلة)
- توجد نسخ قديمة في `lib/newui/` بنفس اسم ملفات `lib/screens/` (bible_screen، module_screen، plan_screen، ...). **غير متصلة** بـmain.dart، فهي خارج النطاق. لازم تتحذف في تنظيف لاحق (لم تُحذف في هذه المرحلة).
- `GlassPanel` (glass.dart): لا استخدام فعلي خارج تعريفه.

## تكرار المكونات (مقصود أم لا)
- RefGlass: مصدر القيم وhelpers (glassSurface/glassCircle/fillGradient). مستخدم من كل المكونات.
- NxGlassCard: الكارت الرسمي (blur + rim + ظل). GlassCard = wrapper عليه.
- NxPressable: حركة الضغط الرسمية. PressScale = wrapper عليه.
- NxButton / NxGlassIconButton: الأزرار الرسمية.
- GlassSheet / GlassLens: مكونات مستقلة (قرار محسوم) — ليسوا تكرار لأن شكلهم مختلف (blur وcaustic).
- NxGlassSheet (sheets.dart): الشيت الرسمي للشاشات الجديدة.

## ما يحتاج اختبارات تشغيلية (لم تُشغّل)
1. `flutter pub get` ثم `flutter analyze` (الأخطاء المتوقعة: imports، ومعاملات مفقودة).
2. `flutter test` (مجلد test/ موجود فيه ملف _tmp_agpeya_table_test.dart).
3. `flutter build apk --release` أو `flutter build ios --no-codesign` للتحقق من الـBuild.

## ما يحتاج مراجعة بصرية على الجهاز
- حالات الاختيار والتشغيل والإنجاز: الأجبية (agpeya)، الصفوف (plan)، bg_picker، prayer_options، sheets.
- PressScale (19 موقع): الإحساس بالضغط 0.975 بدل 0.97.
- NxPressable بالـripple: module (194، 1079، 1428)، coptic (87)، library (InkWell المحوّل).
- كروت CodePen (NxGlassCard): الحد السماوي/الأزرق، والـBackdropFilter في القوائم الطويلة (الأداء).
- شيتات reader/module (GlassSheet/GlassLens): لم تتغير، لكن تأكد من أن الـPressScale داخلها بيشتغل.
- الدوائر navy في agpeya: التباين مع الحالة.

## قائمة المتبقي (بعد هذه المرحلة)
- تنظيف النسخ القديمة في lib/newui/ غير المتصلة.
- توحيد GlassSheet/GlassLens داخلياً (فقط إذا آمن) بعد الاختبار البصري.
- الكود الموجود في newui/glass_button.dart boards التجريبية: نقلها لـtest/ أو حذفها لاحقاً.


## حالة الفرع عند التأمين
- الفرع المحلي: `claude/full-glass-redesign-2026-12-10` عند **5e140ac**. الشجرة نظيفة (لا تعديلات غير محفوظة).
- الـremote: نفس الفرع عند `88296391` (أول رفع). الفرق = 27 commit محلي لم يُرفع (لا توجد صلاحية كتابة في البيئة).
- main على remote: `1023676`. لم يُعدّل، لا Merge.
- الرفع: غير ممكن من البيئة (لا توجد بيانات اعتماد: لا GH_TOKEN، لا credential helper، لا gh CLI). ولم يُطلب token داخل المحادثة.
- الـpatches الكاملة (27) في `/mnt/user-data/outputs/push-ready/` للتطبيق على جهاز المستخدم.
- **لم يُشغّل:** flutter pub get، flutter analyze، flutter test، Release Build (Flutter SDK غير متاح).
