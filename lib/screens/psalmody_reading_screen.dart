import 'package:flutter/material.dart';
import '../app_state.dart';

/// One paragraph of a psalmody section, with its معرّب line when we have one.
///
/// [arabic] is our own Arabic text, unchanged. [ma3rab] is the Coptic written
/// in Arabic letters, taken from the reference only when it matched this
/// paragraph verbatim. A null [ma3rab] means we have nothing for this
/// paragraph: it is shown as Arabic alone, never guessed.
class PsalmodyLine {
  final String arabic;
  final String? ma3rab;
  const PsalmodyLine(this.arabic, {this.ma3rab});

  bool get hasMa3rab => ma3rab != null && ma3rab!.trim().isNotEmpty;
}

const Color _paper = Color(0xFFFFFFFF);
const Color _paperAlt = Color(0xFFF4F6F9);
const Color _paperInk = Color(0xFF1F2430);
const Color _paperInkSoft = Color(0xFF5A6474);
const Color _paperRed = Color(0xFFC62828);
const Color _paperLine = Color(0xFFE3E7EE);
const Color _ma3rabInk = Color(0xFF1B4F72);

/// Reading screen for one psalmody section: Arabic with its معرّب beside it.
///
/// The second column only exists where a paragraph actually has a معرّب. A
/// section with none shows Arabic full width and the معرّب toggle is disabled,
/// so there is never an empty column.
class PsalmodyReadingScreen extends StatefulWidget {
  final String title;
  final List<PsalmodyLine> lines;

  const PsalmodyReadingScreen({super.key, required this.title, required this.lines});

  @override
  State<PsalmodyReadingScreen> createState() => _PsalmodyReadingScreenState();
}

class _PsalmodyReadingScreenState extends State<PsalmodyReadingScreen> {
  bool _ar = true;
  bool _ma = true;

  bool get _sectionHasMa => widget.lines.any((l) => l.hasMa3rab);

  @override
  Widget build(BuildContext context) {
    final withMa = widget.lines.where((l) => l.hasMa3rab).length;
    final total = widget.lines.length;
    final showMa = _sectionHasMa && _ma;
    final showAr = _ar;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _paper,
        body: SafeArea(
          child: Column(
            children: [
              _Header(title: widget.title),
              _Toggles(
                ar: _ar,
                ma: showMa,
                hasMa: _sectionHasMa,
                onAr: _sectionHasMa ? () => setState(() => _ar = !_ar) : null,
                onMa: _sectionHasMa ? () => setState(() => _ma = !_ma) : null,
              ),
              if (_sectionHasMa)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      showAr ? '$withMa من $total فقرة فيها معرّب' : 'معرّب بس: $withMa من $total فقرة',
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(fontFamily: 'Cairo', color: _paperInkSoft, fontSize: 12, height: 1.4),
                    ),
                  ),
                ),
              Container(height: 1, color: _paperLine),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: total,
                  itemBuilder: (_, i) {
                    final line = widget.lines[i];
                    if (!showAr && !(showMa && line.hasMa3rab)) {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      color: i.isEven ? _paper : _paperAlt,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: showAr && showMa && line.hasMa3rab
                          ? _Pair(line: line)
                          : showAr
                              ? _ArabicOnly(line: line, showLabel: showMa)
                              : _MaOnly(line: line),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  const _Header({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Text(
        title,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        style: const TextStyle(fontFamily: 'Cairo', color: _paperRed, fontSize: 17, height: 1.45, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _Toggles extends StatelessWidget {
  final bool ar;
  final bool ma;
  final bool hasMa;
  final VoidCallback? onAr;
  final VoidCallback? onMa;
  const _Toggles({required this.ar, required this.ma, required this.hasMa, required this.onAr, required this.onMa});

  Widget _chip(String label, bool on, VoidCallback? tap) {
    final enabled = tap != null;
    final bg = !enabled
        ? const Color(0xFFEDEFF3)
        : on
            ? _ma3rabInk
            : const Color(0xFFEDEFF3);
    final fg = !enabled
        ? const Color(0xFFA6AEBC)
        : on
            ? Colors.white
            : _paperInkSoft;
    return GestureDetector(
      onTap: tap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: 'Cairo', color: fg, fontSize: 13.5, fontWeight: FontWeight.w700)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      child: Row(
        children: [
          _chip('عربي', ar, onAr),
          const SizedBox(width: 8),
          _chip('معرّب', ma, onMa),
          if (!hasMa) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Text('مفيش معرّب للمقطع ده',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.left,
                  style: const TextStyle(fontFamily: 'Cairo', color: _paperInkSoft, fontSize: 11.5)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  final PsalmodyLine line;
  const _Pair({required this.line});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            line.ma3rab!,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: TextStyle(fontFamily: AppState.verseFontFamily, fontWeight: AppState.verseWeight, color: _ma3rabInk, fontSize: 14.5, height: 1.9),
          ),
        ),
        Container(
          width: 1,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          color: _paperLine,
        ),
        Expanded(
          flex: 5,
          child: Text(
            line.arabic,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: TextStyle(fontFamily: AppState.verseFontFamily, fontWeight: AppState.verseWeight, color: _paperInk, fontSize: 15, height: 1.85),
          ),
        ),
      ],
    );
  }
}

class _MaOnly extends StatelessWidget {
  final PsalmodyLine line;
  const _MaOnly({required this.line});

  @override
  Widget build(BuildContext context) {
    return Text(
      line.ma3rab!,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      style: TextStyle(fontFamily: AppState.verseFontFamily, fontWeight: AppState.verseWeight, color: _ma3rabInk, fontSize: 15, height: 1.9),
    );
  }
}

class _ArabicOnly extends StatelessWidget {
  final PsalmodyLine line;
  final bool showLabel;
  const _ArabicOnly({required this.line, required this.showLabel});

  @override
  Widget build(BuildContext context) {
    return Text(
      line.arabic,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      style: TextStyle(fontFamily: AppState.verseFontFamily, fontWeight: AppState.verseWeight, color: _paperInk, fontSize: 15, height: 1.85),
    );
  }
}
