import 'package:flutter/material.dart';

import 'models.dart';

ContentEntry _e(String m, String id, String title, String cat, {String? sub}) =>
    ContentEntry(id: '$m-$id', moduleId: m, title: title, category: cat, subtitle: sub);

/// هيكل الأقسام والعناوين بس. مفيش نصوص هنا: النصوص بتتضاف لما يبقى لها مصدر موثّق.
class ContentRegistry {

  static const _svd = SourceInfo(
    name: 'الكتاب المقدس - ترجمة فان دايك',
    license: LicenseStatus.publicDomain,
    redistributionInApkAllowed: true,
    verification: VerificationStatus.verified,
    licenseNote: 'ملك عام. النصوص الكتابية فقط. باقي صلوات الساعة قيد التوثيق.',
  );

  // نصوص الخولاجي والإبصلمودية من موقع الأنبا تكلا، مضافة بموافقة Marco على مسؤوليته الشخصية.
  static const _st = SourceInfo(
    name: 'موقع الأنبا تكلا هيمانوت (St-Takla.org)',
    reference: 'https://st-takla.org',
    license: LicenseStatus.permissionGranted,
    licenseNote: 'الموقع مش بينص على ترخيص صريح لإعادة التوزيع. الإضافة بموافقة Marco على مسؤوليته الشخصية، مع ذكر المصدر.',
    redistributionInApkAllowed: true,
    attribution: 'الأنبا تكلا هيمانوت',
    verification: VerificationStatus.verified,
  );

  // ترتيب أقسام صلاة الغروب (الساعة 11) زي ما في تقسيم Marco. المزامير بترقيم السبعينية في الأجبية = ترقيم العبري + 1 في فان دايك.
  static ContentSection _ps(int lxx) => ContentSection(
      id: 'ps$lxx', title: 'مزمور $lxx', scripture: (book: 18, chapter: lxx + 1, from: 1, to: 999));

  static final List<ContentSection> _vespersSections = [
    const ContentSection(id: 'lords', title: 'الصلاة الربانية'),
    const ContentSection(id: 'thanks', title: 'صلاة الشكر'),
    ContentSection(id: 'ps50', title: 'المزمور الخمسون', scripture: (book: 18, chapter: 51, from: 1, to: 999)),
    const ContentSection(id: 'start', title: 'بدء الصلاة'),
    for (final n in [116, 117, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128]) _ps(n),
    ContentSection(id: 'gospel', title: 'الإنجيل (لوقا 4: 38 - 41)', scripture: (book: 41, chapter: 4, from: 38, to: 41)),
    const ContentSection(id: 'p1', title: 'القطعة الأولى'),
    const ContentSection(id: 'p2', title: 'القطعة الثانية'),
    const ContentSection(id: 'p3', title: 'القطعة الثالثة'),
    const ContentSection(id: 'kyrie', title: 'كيريي إليسون (يا رب ارحم) 41 مرة'),
    const ContentSection(id: 'holy', title: 'قدوس قدوس قدوس'),
    const ContentSection(id: 'lords2', title: 'الصلاة الربانية'),
    const ContentSection(id: 'absol', title: 'التحليل'),
    const ContentSection(id: 'petition', title: 'طلبة تقال آخر كل ساعة'),
  ];

  /// أجزاء الساعة زي ما بتتقرأ في الأجبية: عنوان كل جزء، والنص لما يبقى له مصدر.
  /// المزامير والإنجيل الخاصين بكل ساعة لسه محتاجين مصدر موثّق، فبيظهروا بعنوان عام
  /// من غير رقم مزمور أو مرجع إنجيل مُخترع.
  static const List<ContentSection> _hourParts = [
    ContentSection(id: 'lords', title: 'الصلاة الربانية'),
    ContentSection(id: 'thanks', title: 'صلاة الشكر'),
    ContentSection(id: 'ps50', title: 'المزمور الخمسون', scripture: (book: 18, chapter: 51, from: 1, to: 999)),
    ContentSection(id: 'start', title: 'بدء الصلاة'),
    ContentSection(id: 'psalms', title: 'مزامير الساعة'),
    ContentSection(id: 'gospel', title: 'الإنجيل'),
    ContentSection(id: 'p1', title: 'القطعة الأولى'),
    ContentSection(id: 'p2', title: 'القطعة الثانية'),
    ContentSection(id: 'p3', title: 'القطعة الثالثة'),
    ContentSection(id: 'kyrie', title: 'كيريي إليسون (يا رب ارحم) ٤١ مرة'),
    ContentSection(id: 'holy', title: 'قدوس قدوس قدوس'),
    ContentSection(id: 'lords2', title: 'الصلاة الربانية'),
    ContentSection(id: 'absol', title: 'التحليل'),
    ContentSection(id: 'petition', title: 'طلبة تقال آخر كل ساعة'),
  ];

  static final List<ContentModule> modules = [
    ContentModule(
      id: 'agpeya',
      title: 'الأجبية',
      subtitle: 'الصلوات السبع ونصف الليل',
      icon: Icons.menu_book,
      status: ModuleStatus.listReady,
      searchable: true,
      categories: const [ContentCategory('hours', 'صلوات النهار'), ContentCategory('night', 'صلوات الليل'), ContentCategory('other', 'صلوات أخرى')],
      entries: [
        ContentEntry(id: 'agpeya-prime', moduleId: 'agpeya', title: 'صلاة باكر', category: 'hours', subtitle: 'الساعة الأولى', sections: _hourParts, source: _svd),
        ContentEntry(id: 'agpeya-terce', moduleId: 'agpeya', title: 'صلاة الساعة الثالثة', category: 'hours', sections: _hourParts, source: _svd),
        ContentEntry(id: 'agpeya-sext', moduleId: 'agpeya', title: 'صلاة الساعة السادسة', category: 'hours', sections: _hourParts, source: _svd),
        ContentEntry(id: 'agpeya-none', moduleId: 'agpeya', title: 'صلاة الساعة التاسعة', category: 'hours', sections: _hourParts, source: _svd),
        ContentEntry(id: 'agpeya-vespers', moduleId: 'agpeya', title: 'صلاة الغروب', category: 'hours', subtitle: 'الساعة الحادية عشر', sections: _vespersSections, source: _svd),
        ContentEntry(id: 'agpeya-compline', moduleId: 'agpeya', title: 'صلاة النوم', category: 'night', subtitle: 'الساعة الثانية عشر', sections: _hourParts, source: _svd),
        ContentEntry(id: 'agpeya-veil', moduleId: 'agpeya', title: 'صلاة الستار', category: 'night', sections: _hourParts, source: _svd),
        ContentEntry(id: 'agpeya-night1', moduleId: 'agpeya', title: 'نصف الليل: الخدمة الأولى', category: 'night', sections: _hourParts, source: _svd),
        ContentEntry(id: 'agpeya-night2', moduleId: 'agpeya', title: 'نصف الليل: الخدمة الثانية', category: 'night', sections: _hourParts, source: _svd),
        ContentEntry(id: 'agpeya-night3', moduleId: 'agpeya', title: 'نصف الليل: الخدمة الثالثة', category: 'night', sections: _hourParts, source: _svd),
        _e('agpeya', 'other', 'صلوات أخرى', 'other'),
      ],
    ),
    const ContentModule(
      id: 'calendar',
      title: 'التقويم القبطي',
      subtitle: 'تاريخ اليوم والمناسبات والأعياد',
      icon: Icons.calendar_month,
      status: ModuleStatus.planned,
      categories: [ContentCategory('today', 'تاريخ اليوم'), ContentCategory('feasts', 'مناسبات وأعياد'), ContentCategory('fasts', 'الأصوام')],
    ),
    const ContentModule(
      id: 'readings',
      title: 'قراءات اليوم والقطمارس',
      subtitle: 'قراءات كل يوم مربوطة بالتقويم',
      icon: Icons.event_note,
      status: ModuleStatus.planned,
      searchable: true,
      categories: [ContentCategory('daily', 'قراءات اليوم'), ContentCategory('sundays', 'قراءات الآحاد'), ContentCategory('feasts', 'الأعياد')],
    ),
    const ContentModule(
      id: 'synaxarium',
      title: 'السنكسار',
      subtitle: 'سير القديسين حسب اليوم القبطي',
      icon: Icons.auto_stories,
      status: ModuleStatus.planned,
      searchable: true,
      categories: [ContentCategory('byday', 'حسب اليوم'), ContentCategory('byname', 'بالاسم')],
    ),
    const ContentModule(
      id: 'psalmody',
      title: 'الإبصلمودية',
      subtitle: 'التسبحة السنوية والكيهكية',
      icon: Icons.music_note,
      status: ModuleStatus.listReady,
      searchable: true,
      categories: [
        ContentCategory('annual', 'التسبحة السنوية'),
        ContentCategory('theotokia', 'الثيؤطوكيات'),
        ContentCategory('doxology', 'الذكصولوجيات'),
        ContentCategory('arba3', 'أرباع الناقوس'),
        ContentCategory('epsalia', 'الإبصاليات'),
        ContentCategory('kiahk', 'تسبحة كيهك'),
        ContentCategory('dallal', 'دلال شهر كيهك'),
        ContentCategory('defnar', 'الدفنار'),
      ],
      entries: [
        ContentEntry(id: 'ps-01', moduleId: 'psalmody', title: 'التسبحة السنوية', category: 'annual', subtitle: '16 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-02', moduleId: 'psalmody', title: 'ثيؤطوكية الأحد', category: 'theotokia', subtitle: '26 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-03', moduleId: 'psalmody', title: 'ختام الثيؤطوكيات والطلبات', category: 'theotokia', subtitle: 'لحنان', localContent: true, source: _st),
        ContentEntry(id: 'ps-04', moduleId: 'psalmody', title: 'ثيؤطوكيات أيام الأسبوع', category: 'theotokia', subtitle: '62 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-05', moduleId: 'psalmody', title: 'ذكصولوجيات باكر', category: 'doxology', subtitle: '8 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-06', moduleId: 'psalmody', title: 'أرباع الناقوس', category: 'arba3', subtitle: '34 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-07', moduleId: 'psalmody', title: 'ذكصولوجيات واطس والقديسين', category: 'doxology', subtitle: '30 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-08', moduleId: 'psalmody', title: 'ذكصولوجيات المناسبات والأعياد', category: 'doxology', subtitle: '39 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-09', moduleId: 'psalmody', title: 'الإبصاليات الموسمية', category: 'epsalia', subtitle: '11 إبصالية', localContent: true, source: _st),
        ContentEntry(id: 'ps-10', moduleId: 'psalmody', title: 'تسبحة كيهك 1', category: 'kiahk', subtitle: '19 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-11', moduleId: 'psalmody', title: 'تسبحة كيهك 2', category: 'kiahk', subtitle: '19 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-12', moduleId: 'psalmody', title: 'تسبحة كيهك 3', category: 'kiahk', subtitle: '19 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-13', moduleId: 'psalmody', title: 'تسبحة كيهك 4', category: 'kiahk', subtitle: '13 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-14', moduleId: 'psalmody', title: 'تسبحة كيهك 5', category: 'kiahk', subtitle: '17 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-15', moduleId: 'psalmody', title: 'تسبحة كيهك 6', category: 'kiahk', subtitle: '13 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-16', moduleId: 'psalmody', title: 'تسبحة كيهك 7', category: 'kiahk', subtitle: '17 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-17', moduleId: 'psalmody', title: 'تسبحة كيهك 8', category: 'kiahk', subtitle: '16 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-18', moduleId: 'psalmody', title: 'تسبحة كيهك 9', category: 'kiahk', subtitle: '7 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-19', moduleId: 'psalmody', title: 'دلال شهر كيهك 1', category: 'dallal', subtitle: '4 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-20', moduleId: 'psalmody', title: 'دلال شهر كيهك 2', category: 'dallal', subtitle: '5 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-21', moduleId: 'psalmody', title: 'دلال شهر كيهك 3', category: 'dallal', subtitle: 'لحنان', localContent: true, source: _st),
        ContentEntry(id: 'ps-22', moduleId: 'psalmody', title: 'دلال شهر كيهك 4', category: 'dallal', subtitle: '4 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-23', moduleId: 'psalmody', title: 'دلال شهر كيهك 5', category: 'dallal', subtitle: '4 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-24', moduleId: 'psalmody', title: 'دلال شهر كيهك 6', category: 'dallal', subtitle: '4 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-25', moduleId: 'psalmody', title: 'دلال شهر كيهك 7', category: 'dallal', subtitle: '5 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-26', moduleId: 'psalmody', title: 'دلال شهر كيهك 8', category: 'dallal', subtitle: '4 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-27', moduleId: 'psalmody', title: 'دلال شهر كيهك 9', category: 'dallal', subtitle: '8 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-28', moduleId: 'psalmody', title: 'دلال شهر كيهك 10', category: 'dallal', subtitle: '7 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-29', moduleId: 'psalmody', title: 'دلال شهر كيهك 11', category: 'dallal', subtitle: '7 ألحان', localContent: true, source: _st),
        ContentEntry(id: 'ps-30', moduleId: 'psalmody', title: 'دلال شهر كيهك 12', category: 'dallal', subtitle: '12 لحنًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-31', moduleId: 'psalmody', title: 'دفنار شهر توت', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-32', moduleId: 'psalmody', title: 'دفنار شهر بابة', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-33', moduleId: 'psalmody', title: 'دفنار شهر هاتور', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-34', moduleId: 'psalmody', title: 'دفنار شهر كيهك', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-35', moduleId: 'psalmody', title: 'دفنار شهر طوبة', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-36', moduleId: 'psalmody', title: 'دفنار شهر أمشير', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-37', moduleId: 'psalmody', title: 'دفنار شهر برمهات', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-38', moduleId: 'psalmody', title: 'دفنار شهر برمودة', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-39', moduleId: 'psalmody', title: 'دفنار شهر بشنس', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-40', moduleId: 'psalmody', title: 'دفنار شهر بؤونة', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-41', moduleId: 'psalmody', title: 'دفنار شهر أبيب', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-42', moduleId: 'psalmody', title: 'دفنار شهر مسرى', category: 'defnar', subtitle: '30 يومًا', localContent: true, source: _st),
        ContentEntry(id: 'ps-43', moduleId: 'psalmody', title: 'دفنار شهر النسيء', category: 'defnar', subtitle: '6 أيام', localContent: true, source: _st),
      ],
    ),
    const ContentModule(
      id: 'khulagy',
      title: 'الخولاجي',
      subtitle: 'القداسات والصلوات والمردات',
      icon: Icons.library_books_outlined,
      status: ModuleStatus.listReady,
      searchable: true,
      categories: [
        ContentCategory('liturgies', 'القداسات'),
        ContentCategory('prayers', 'الصلوات'),
        ContentCategory('kesma', 'القسمة'),
        ContentCategory('maradat', 'مردات خدمة الشماس'),
      ],
      entries: [
        ContentEntry(id: 'kh-vespers', moduleId: 'khulagy', title: 'رفع بخور عشية وباكر', category: 'prayers', subtitle: '24 جزءًا', localContent: true, source: _st),
        ContentEntry(id: 'kh-basil', moduleId: 'khulagy', title: 'القداس الباسيلي', category: 'liturgies', subtitle: 'للقديس باسيليوس الكبير - 67 جزءًا', localContent: true, source: _st),
        ContentEntry(id: 'kh-gregory', moduleId: 'khulagy', title: 'القداس الغريغوري', category: 'liturgies', subtitle: 'للقديس غريغوريوس - 34 جزءًا', localContent: true, source: _st),
        ContentEntry(id: 'kh-cyril', moduleId: 'khulagy', title: 'القداس الكيرلسي', category: 'liturgies', subtitle: 'للقديس كيرلس - 41 جزءًا', localContent: true, source: _st),
        ContentEntry(id: 'sv-kesma', moduleId: 'khulagy', title: 'القسمة', category: 'kesma', subtitle: 'أقسمة الأعياد والمواسم - 47 قسمة', localContent: true, source: _st),
        ContentEntry(id: 'kh-laqan', moduleId: 'khulagy', title: 'صلاة لقان عيد الرسل', category: 'prayers', subtitle: '15 جزءًا', localContent: true, source: _st),
        ContentEntry(id: 'kh-qandil', moduleId: 'khulagy', title: 'صلاة القنديل (سر مسحة المرضى)', category: 'prayers', subtitle: 'الصلوات السبع - 41 جزءًا', localContent: true, source: _st),
        ContentEntry(id: 'kh-maradat', moduleId: 'khulagy', title: 'مردات خدمة الشماس', category: 'maradat', subtitle: '142 مرد', localContent: true, source: _st),
      ],
    ),
    const ContentModule(
      id: 'sagda',
      title: 'السجدة',
      subtitle: 'مقدمة السجدة والسجدات الثلاث',
      icon: Icons.self_improvement,
      status: ModuleStatus.planned,
      categories: [ContentCategory('sagda', 'السجدة')],
    ),
    const ContentModule(
      id: 'services',
      title: 'خدمات طقسية أخرى',
      subtitle: 'البصخة، اللقان، القنديل، القسم',
      icon: Icons.church_outlined,
      status: ModuleStatus.planned,
      categories: [ContentCategory('holyweek', 'أسبوع الآلام'), ContentCategory('lakan', 'اللقان'), ContentCategory('kandil', 'القنديل'), ContentCategory('occasions', 'مناسبات')],
    ),
  ];

  static ContentModule byId(String id) => modules.firstWhere((m) => m.id == id);
}
