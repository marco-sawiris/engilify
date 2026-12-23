// فحص قبول: التلوين كلمة-كلمة في الأجبية — كلمة واحدة بس متلوّنة، وبتتحرك مع
// التقدّم، و«بدون تلوين» بيسيب النص عادي.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/v3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<TextSpan> words(TextSpan s) => s.children!
      .whereType<TextSpan>()
      .where((w) => w.text != ' ')
      .toList();

  const plain = Color(0xFFE6EBF0);
  int colored(TextSpan s) =>
      words(s).where((w) => w.style?.color != plain).length;

  test('كلمة واحدة بس هي اللي بتتلوّن، وبتتحرك مع التقدّم', () {
    AppState.syncColor.value = 0xFF20C7E8;
    const base = TextStyle(color: plain);
    final a = syncWordSpan('أ ب ج د هـ', 0.0, base, 2);
    expect(colored(a), 1, reason: 'كلمة واحدة متلوّنة');
    expect(words(a).first.style?.color, const Color(0xFF20C7E8));
    expect(words(a).last.style?.color, const Color(0xFFE6EBF0));

    final b = syncWordSpan('أ ب ج د هـ', 0.95, base, 2);
    expect(colored(b), 1);
    expect(words(b).last.style?.color, const Color(0xFF20C7E8));
    expect(words(b).first.style?.color, const Color(0xFFE6EBF0));

    expect(words(b).map((w) => w.text).join(' '), 'أ ب ج د هـ');
  });

  test('من غير صوت أو من غير لون: النص عادي', () {
    AppState.syncColor.value = 0xFF20C7E8;
    const base = TextStyle(color: plain);
    final idle = syncWordSpan('أ ب ج د', null, base, 2);
    expect(idle.children, isNull);
    expect(idle.text, 'أ ب ج د');

    final off = syncWordSpan('أ ب ج د', 0.5, base, 0);
    expect(off.children, isNull);

    AppState.syncColor.value = null;
    final noTint = syncWordSpan('أ ب ج د', 0.5, base, 2);
    expect(noTint.children, isNull);
  });

  test('بداية الجزء في التسجيل بتتقدّر بنسبة طول نصه', () {
    // ٣ أجزاء: ١٠٠ + ٣٠٠ + ٦٠٠ حرف = ١٠٠٠، وتسجيلات ٤٠ دقيقة.
    const cum = [0, 100, 400, 1000];
    const dur = 40 * 60 * 1000;
    expect(agpeyaSectionStartMs(cum: cum, total: 1000, i: 0, durMs: dur), 0);
    expect(agpeyaSectionStartMs(cum: cum, total: 1000, i: 1, durMs: dur), 240000);
    expect(agpeyaSectionStartMs(cum: cum, total: 1000, i: 2, durMs: dur), 960000);
    expect(agpeyaSectionStartMs(cum: cum, total: 1000, i: 3, durMs: dur), dur);
    // بث مباشر من غير مدة: مفيش تمرير.
    expect(agpeyaSectionStartMs(cum: cum, total: 1000, i: 1, durMs: 0), -1);
  });
}
