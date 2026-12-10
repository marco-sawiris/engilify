import 'package:flutter/material.dart';

import '../app_state.dart';
import '../glass.dart';
import '../widgets.dart';
import 'about_screen.dart';
import 'settings_panels.dart';
import 'setup_screen.dart';

/// الإعدادات — قائمة واحدة فيها كل حاجة (طلب ماركو: «اعملهم كلهم تاني جوة
/// الاعدادات»). كل صف بيفتح الشيت بتاعه، و«عن التطبيق» صفحة لوحدها.
/// الصفحة دي هي نقطة الدخول من صفحة القراءة ومن «مكتبتي».
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final current = AppState.bgById(AppState.bgId.value);
    final font = AppState.scriptureFont;
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'الإعدادات', color: fg),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                      appScreenGutter, 8, appScreenGutter, 28),
                  children: [
                    GlassCard(
                      radius: 22,
                      // ماركو: «شيل التحديد الأبيض» — حافة سيان خفيفة بس،
                      // مفيش حدود بيضاء ولا لمعة بيضاء.
                      edge: cyan.withValues(alpha: 0.35),
                      gloss: false,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 2),
                      child: Column(
                        children: [
                          _row(
                            fg,
                            Icons.palette_rounded,
                            'الثيمات',
                            current.light ? 'فاتح' : 'غامق',
                            onTap: () => showThemeSheet(context,
                                onChanged: _refresh),
                          ),
                          _divider(),
                          _row(
                            fg,
                            Icons.text_fields_rounded,
                            'الخط',
                            '${fontLabelOf(font.id)} · '
                                '\u2066${(AppState.fontScale.value * 100).round()}٪\u2069',
                            onTap: () =>
                                showFontSheet(context, onChanged: _refresh),
                          ),
                          _divider(),
                          _row(
                            fg,
                            Icons.wallpaper_rounded,
                            'الفيديو والخلفية',
                            current.label.replaceAll(' (فيديو)', ''),
                            onTap: () =>
                                showBgSheet(context, onChanged: _refresh),
                          ),
                          _divider(),
                          _row(
                            fg,
                            Icons.graphic_eq_rounded,
                            'الصوت',
                            ambientLabelOf(AppState.ambientId.value),
                            onTap: () =>
                                showSoundSheet(context, onChanged: _refresh),
                          ),
                          _divider(),
                          _row(
                            fg,
                            Icons.menu_book_rounded,
                            'إعدادات القراءة',
                            '',
                            chevron: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SetupScreen()),
                            ),
                          ),
                          _divider(),
                          // «عن التطبيق» آخر صف في نفس الكارت (طلب ماركو:
                          // مفيش كارت لوحده ولا فراغ في النص).
                          _row(
                            fg,
                            Icons.info_outline_rounded,
                            'عن التطبيق',
                            '',
                            chevron: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AboutScreen()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() => Divider(
        height: 1,
        thickness: 1,
        color: Colors.white.withValues(alpha: 0.06),
      );

  Widget _row(
    Color fg,
    IconData icon,
    String label,
    String value, {
    bool chevron = false,
    VoidCallback? onTap,
  }) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          Icon(icon, color: cyan, size: 20),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 12.5),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: chevron
                ? Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Icon(Icons.chevron_right_rounded,
                        size: 20, color: fg.withValues(alpha: 0.45)),
                  )
                : Text(
                    value,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return PressScale(onTap: onTap, child: row);
  }
}
