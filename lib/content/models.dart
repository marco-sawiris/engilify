import 'package:flutter/material.dart';

/// حالة ترخيص المصدر. "unknown" تفضل مجهولة لحد ما حد يتحقق.
enum LicenseStatus { unknown, publicDomain, licensed, permissionGranted, restricted }

/// حالة التحقق من المصدر.
enum VerificationStatus { unverified, inReview, verified }

/// بيانات مصدر أي محتوى. ما فيش محتوى بيدخل التطبيق من غير سجل مصدر.
class SourceInfo {
  final String name;
  final String? publisher;
  final String? reference; // رابط أو مرجع
  final LicenseStatus license;
  final String? licenseNote;
  final bool? offlineDistributionAllowed; // null = غير معروف
  final bool? redistributionInApkAllowed; // null = غير معروف
  final String? attribution;
  final VerificationStatus verification;
  final DateTime? verifiedAt;

  const SourceInfo({
    required this.name,
    this.publisher,
    this.reference,
    this.license = LicenseStatus.unknown,
    this.licenseNote,
    this.offlineDistributionAllowed,
    this.redistributionInApkAllowed,
    this.attribution,
    this.verification = VerificationStatus.unverified,
    this.verifiedAt,
  });

  /// مسموح عرضه جوه التطبيق؟ بس لو متحقق منه ومسموح توزيعه في الـAPK.
  bool get cleared =>
      verification == VerificationStatus.verified &&
      redistributionInApkAllowed == true &&
      (license == LicenseStatus.publicDomain ||
          license == LicenseStatus.licensed ||
          license == LicenseStatus.permissionGranted);
}

/// جزء من نص (قسم أو قسم فرعي) قابل للقراءة في القارئ.
class ContentSection {
  final String id;
  final String title;
  final List<String> paragraphs;

  /// القبطي المعرّب لكل فقرة (نفس ترتيب [paragraphs])، أو null لو مفيش معرب.
  /// الفقرة اللي معربها فاضي بتتعرض عربي بس.
  final List<String>? ma3rab;
  final List<ContentSection> children;

  /// مرجع كتابي (سفر، أصحاح، من آية، إلى آية) بيتقرأ من نص فان دايك وقت العرض.
  final ({int book, int chapter, int from, int to})? scripture;

  /// عدد التكرار (مثلاً كِيريي إِيليسونُ ٤١ مرة): لو أكبر من صفر بيظهر عدّاد تحت النص.
  final int repeat;
  const ContentSection({required this.id, required this.title, this.paragraphs = const [], this.ma3rab, this.children = const [], this.scripture, this.repeat = 0});
  bool get hasBody => paragraphs.isNotEmpty || scripture != null;
}

/// عنصر محتوى: صلاة، قراءة، لحن، إلخ.
class ContentEntry {
  final String id;
  final String moduleId;
  final String title;
  final String? subtitle;
  final String category;
  final List<ContentSection> sections;
  final SourceInfo? source;
  final List<String> audioTrackIds; // ربط مستقبلي بالصوت
  /// النص بيتحمّل من ملف محلي (assets/local_content) وقت فتح العنصر، مش من هنا.
  final bool localContent;
  const ContentEntry({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.category,
    this.subtitle,
    this.sections = const [],
    this.source,
    this.audioTrackIds = const [],
    this.localContent = false,
  });

  /// فيه نص جاهز للعرض؟ بس لو فيه أقسام ومصدر متحقق منه.
  bool get hasText =>
      (localContent || sections.any((x) => x.hasBody)) && (source?.cleared ?? false);
  bool get hasAudio => audioTrackIds.isNotEmpty;
}

class ContentCategory {
  final String id;
  final String title;
  const ContentCategory(this.id, this.title);
}

/// حالة القسم للمستخدم.
enum ModuleStatus { listReady, planned }

class ContentModule {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final ModuleStatus status;
  final bool searchable;
  final List<ContentCategory> categories;
  final List<ContentEntry> entries;
  const ContentModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
    this.searchable = false,
    this.categories = const [],
    this.entries = const [],
  });

  int get textCount => entries.where((e) => e.hasText).length;
  int get audioCount => entries.where((e) => e.hasAudio).length;
}
