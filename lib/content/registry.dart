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
        _e('agpeya', 'prime', 'صلاة باكر', 'hours', sub: 'الساعة الأولى'),
        _e('agpeya', 'terce', 'صلاة الساعة الثالثة', 'hours'),
        _e('agpeya', 'sext', 'صلاة الساعة السادسة', 'hours'),
        _e('agpeya', 'none', 'صلاة الساعة التاسعة', 'hours'),
        ContentEntry(id: 'agpeya-vespers', moduleId: 'agpeya', title: 'صلاة الغروب', category: 'hours', subtitle: 'الساعة الحادية عشر', sections: _vespersSections, source: _svd),
        _e('agpeya', 'compline', 'صلاة النوم', 'night', sub: 'الساعة الثانية عشر'),
        _e('agpeya', 'veil', 'صلاة الستار', 'night'),
        _e('agpeya', 'night1', 'نصف الليل: الخدمة الأولى', 'night'),
        _e('agpeya', 'night2', 'نصف الليل: الخدمة الثانية', 'night'),
        _e('agpeya', 'night3', 'نصف الليل: الخدمة الثالثة', 'night'),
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
      status: ModuleStatus.planned,
      categories: [ContentCategory('annual', 'السنوية'), ContentCategory('kiahk', 'الكيهكية'), ContentCategory('hymns', 'ألحان')],
    ),
    const ContentModule(
      id: 'khulagy',
      title: 'الخولاجي',
      subtitle: 'القداسات والصلوات والمردات',
      icon: Icons.library_books_outlined,
      status: ModuleStatus.planned,
      categories: [ContentCategory('liturgies', 'القداسات'), ContentCategory('prayers', 'الصلوات'), ContentCategory('responses', 'المردات')],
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
