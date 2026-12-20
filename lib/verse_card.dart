import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'app_state.dart';
import 'glass_core/glass_core.dart';
import 'bible.dart';
import 'reading_plan.dart';

/// كارت آية جاهز للمشاركة كصورة.
class VerseCard extends StatelessWidget {
  final String bookName;
  final int chapter;
  final int verse;
  final String text;

  const VerseCard({
    super.key,
    required this.bookName,
    required this.chapter,
    required this.verse,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 330,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF1A2456), Color(0xFF0B1030)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
            color: Colors.white.withValues(alpha: 0.20), width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('$bookName ${arNum(chapter)}:${arNum(verse)}',
                  style: const TextStyle(
                      color: gold, fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            text.trim(),
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              height: 2.0,
              fontWeight: FontWeight.w600,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Text('Engilify',
                  style: TextStyle(
                      color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'Cairo')),
              const SizedBox(width: 8),
              Expanded(
                child: Text('بدل ما تسمع سبوتفاي اسمع الانجيل',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5), fontSize: 9.5, fontFamily: 'Cairo')),
              ),
              Icon(Icons.auto_stories, color: gold.withValues(alpha: 0.85), size: 16),
            ],
          ),
        ],
      ),
    );
  }
}

/// يفتح معاينة الكارت ويشاركه كصورة PNG.
Future<void> showVerseShareSheet(
  BuildContext context, {
  required int bookIndex,
  required int chapter,
  required int verse,
}) async {
  final book = Bible.books[bookIndex];
  final text = book.chapters[chapter - 1][verse - 1];
  final boundary = GlobalKey();

  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    isScrollControlled: true,
    builder: (sheetContext) => Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
      decoration: const BoxDecoration(
        color: Color(0xF20B1030),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            key: boundary,
            child: VerseCard(
              bookName: book.name,
              chapter: chapter,
              verse: verse,
              text: text,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GlassSurface(
                  em: 14,
                  expand: true,
                  onTap: () async {
                    final path = await _capturePng(boundary);
                    if (path == null) return;
                    await SharePlus.instance.share(ShareParams(
                      files: [XFile(path, mimeType: 'image/png')],
                      text: '$text — ${book.name} ${arNum(chapter)}:${arNum(verse)}',
                    ));
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.ios_share, size: 18, color: Colors.white),
                        SizedBox(width: 8),
                        Text('مشاركة',
                            style: TextStyle(
                                fontFamily: 'Cairo',
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<String?> _capturePng(GlobalKey key) async {
  final ctx = key.currentContext;
  if (ctx == null) return null;
  final boundary = ctx.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return null;
  final image = await boundary.toImage(pixelRatio: 3);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) return null;
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/engilify-verse-${DateTime.now().millisecondsSinceEpoch}.png');
  await file.writeAsBytes(bytes.buffer.asUint8List());
  return file.path;
}
