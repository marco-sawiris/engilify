class Track {
  final String id;
  final String title;
  final String subtitle;
  final String audio;
  final String? image;
  final String? bookName;
  final int? chapter;
  final String? syncKey;

  const Track({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.audio,
    this.image,
    this.bookName,
    this.chapter,
    this.syncKey,
  });
}

const List<Track> tracks = [
  Track(
    id: 'barsoum-mark1',
    title: 'إنجيل مرقس - الإصحاح الأول',
    subtitle: 'القمص برسوم إسحاق',
    audio: 'audio/barsoum-mark1.ogg',
    image: 'assets/img/barsoum.jpg',
    bookName: 'مرقس',
    chapter: 1,
    syncKey: 'barsoum-mark1',
  ),
  Track(
    id: 'nasshi-mark1',
    title: 'إنجيل مرقس - الإصحاح الأول',
    subtitle: 'د. عادل نصحي',
    audio: 'audio/nasshi-mark1.ogg',
    image: 'assets/img/nasshi.jpg',
    bookName: 'مرقس',
    chapter: 1,
    syncKey: 'nasshi-mark1',
  ),
  Track(
    id: 'nasshi-mark2',
    title: 'إنجيل مرقس - الإصحاح الثاني',
    subtitle: 'د. عادل نصحي',
    audio: 'audio/nasshi-mark2.ogg',
    image: 'assets/img/nasshi.jpg',
    bookName: 'مرقس',
    chapter: 2,
  ),
  Track(
    id: 'agpeya-bakr-psalm1',
    title: 'مزمور باكر (مزمور ١)',
    subtitle: 'من صلاة باكر - الأجبية',
    audio: 'audio/agpeya-bakr-psalm1.ogg',
    bookName: 'المزامير',
    chapter: 1,
    syncKey: 'agpeya-bakr-psalm1',
  ),
  Track(
    id: 'agpeya-bakr-part1',
    title: 'من صلاة باكر',
    subtitle: 'الأجبية',
    audio: 'audio/agpeya-bakr-part1.ogg',
  ),
];
