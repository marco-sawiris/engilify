import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../reading_plan.dart' show arNum;
import '../widgets.dart';
import 'reader_screen.dart';
import '../liquid_glass.dart' show RefGlass;
import '../newui/widgets.dart' show NxPressable;
import '../book_abbr.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final items = List<String>.from(AppState.bookmarks.reversed);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'العلامات', color: fg),
              Expanded(
                child: items.isEmpty
                    ? Padding(
                        padding: EdgeInsets.fromLTRB(appScreenGutter, 18, appScreenGutter, 28),
                        child: Center(
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: RefGlass.glassCircle(edge: cyan.withValues(alpha: 0.24)),
                                  child: Icon(Icons.bookmark_outline_rounded, color: cyan, size: 25),
                                ),
                                const SizedBox(height: 16),
                                Text('لسه مفيش علامات',
                                    style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Text('اضغط أيقونة العلامة أثناء القراءة عشان تحفظ الإصحاح وترجع له بسهولة.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 12.5, height: 1.7)),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(appScreenGutter, 12, appScreenGutter, 28),
                        children: [
                          GlassCard(
                            radius: 22,
                            strength: 0.55,
                            padding: const EdgeInsets.fromLTRB(17, 16, 17, 15),
                            child: Row(children: [
                              Container(
                                width: 46, height: 48,
                                decoration: RefGlass.glassSurface(15, edge: cyan.withValues(alpha: 0.24)),
                                child: const Icon(Icons.bookmarks_rounded, color: cyan, size: 23),
                              ),
                              const SizedBox(width: 13),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('الإصحاحات المحفوظة', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 3),
                                Text('علاماتك للرجوع السريع أثناء القراءة', style: TextStyle(color: fg.withValues(alpha: 0.55), fontFamily: 'Cairo', fontSize: 11)),
                              ])),
                              Text('${items.length}', style: const TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 23, fontWeight: FontWeight.w800)),
                            ]),
                          ),
                          const SizedBox(height: 18),
                          Row(children: [
                            Container(width: 3, height: 17, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))),
                            const SizedBox(width: 9),
                            Text('كل العلامات', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800)),
                          ]),
                          const SizedBox(height: 10),
                          for (final ref in items) ...[
                            Builder(builder: (context) {
                              final parts = ref.split(':');
                              final bookIndex = Bible.indexOfBook(parts.first);
                              final chapter = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: Material(
                                  color: Colors.transparent,
                                  child: NxPressable(
                                    borderRadius: BorderRadius.circular(19),
                                    onTap: bookIndex < 0 ? null : () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => ReaderScreen(bookIndex: bookIndex, chapter: chapter)),
                                    ),
                                    child: GlassCard(
                                      radius: 19,
                                      strength: 0.52,
                                      padding: const EdgeInsets.fromLTRB(13, 12, 9, 12),
                                      child: Row(children: [
                                        Container(
                                          width: 43, height: 47,
                                          decoration: RefGlass.glassSurface(13, edge: cyan.withValues(alpha: 0.22)),
                                          child: const Icon(Icons.menu_book_rounded, color: cyan, size: 22),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                          Text(bookLabel(parts.first), style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800)),
                                          const SizedBox(height: 3),
                                          Text('الإصحاح ${arNum(chapter)}', style: TextStyle(color: fg.withValues(alpha: 0.58), fontFamily: 'Cairo', fontSize: 11)),
                                        ])),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                                          decoration: RefGlass.glassSurface(10, edge: cyan.withValues(alpha: 0.3)),
                                          child: const Text('فتح', style: TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700)),
                                        ),
                                        const SizedBox(width: 7),
                                        GlassIconButton(
                                          icon: Icons.close_rounded,
                                          onTap: () => setState(() => AppState.toggleBookmark(ref)),
                                          size: 36,
                                          iconSize: 15,
                                          tooltip: 'إزالة العلامة',
                                        ),
                                      ]),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
