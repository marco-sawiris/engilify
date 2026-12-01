import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/models.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/widgets.dart';
import 'player_test.dart' show loadCairo, shoot;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  test('models: unknown license is not cleared', () {
    const s = SourceInfo(name: 'x');
    expect(s.license, LicenseStatus.unknown);
    expect(s.cleared, false);
    final e = ContentEntry(id: 'a', moduleId: 'm', title: 't', category: 'c', sections: const [ContentSection(id: 's', title: 's')], source: s);
    expect(e.hasText, false);
    expect(ContentRegistry.modules.length, 8);
    expect(ContentRegistry.byId('agpeya').entries.length, 11);
    // Vespers is intentionally partial: its scripture sections read from the cleared
    // Van Dyck text, while its non-scripture sections stay as titles only.
    final vespers = ContentRegistry.byId('agpeya').entries.firstWhere((e) => e.id == 'agpeya-vespers');
    expect(vespers.hasText, true);
    expect(vespers.sections.any((s) => s.scripture != null), true);
    expect(vespers.sections.any((s) => s.scripture == null && !s.hasBody), true);
    expect(
      ContentRegistry.byId('agpeya').entries.where((e) => e.id != 'agpeya-vespers').every((e) => !e.hasText),
      true,
    );
    expect(ContentRegistry.modules.where((m) => m.id != 'agpeya').every((m) => m.entries.every((e) => !e.hasText)), true);
  });

  testWidgets('screens', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    await shoot(tester, 'v-fire', const MangaliaScreen(), '60-hub');
    await shoot(tester, 'v-fire', const AgpeyaScreen(), '61-agpeya');
    await shoot(tester, 'v-fire', ModuleScreen(module: ContentRegistry.byId('readings')), '62-readings');
    await shoot(tester, 'v-fire', EntryScreen(entry: ContentRegistry.byId('agpeya').entries.first), '63-entry');
    // شكل الأقسام القابلة للفتح (نص تجريبي للشكل فقط، مش محتوى)
    final demo = Scaffold(
      body: BgBackdrop(
        bg: AppState.bgById('v-fire'),
        child: SafeArea(
          child: Column(children: [
            const TopBar(title: 'صلاة باكر', color: Colors.white),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 20), children: const [
                SectionAccordion(sections: [
                  ContentSection(id: '1', title: 'بدء الصلاة', paragraphs: ['نص تجريبي لعرض الشكل فقط، مش نص الصلاة.', 'سطر ثاني تجريبي لعرض تباعد الأسطر وحجم الخط.']),
                  ContentSection(id: '2', title: 'المزامير'),
                  ContentSection(id: '3', title: 'الإنجيل'),
                  ContentSection(id: '4', title: 'القطع الثلاث'),
                  ContentSection(id: '5', title: 'الصلاة الربانية والتحليل'),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
    await shoot(tester, 'v-fire', demo, '64-accordion');
  });
}
