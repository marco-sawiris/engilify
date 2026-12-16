import 'package:flutter/material.dart';

import '../app_state.dart';
import '../glass.dart';
import '../widgets.dart';
import 'about_screen.dart';
import 'settings_panels.dart';
import 'setup_screen.dart';
import '../newui/tokens.dart' show Nx;
import '../newui/widgets.dart' show NxGlassCard;

/// الإعدادات — قائمة واحدة فيها كل حاجة (طلب ماركو: «اعملهم كلهم تاني جوة
/// الاعدادات»). الصف بيفتح خياراته جوّه الكارت تحته على طول، مفيش شيتات.
/// «إعدادات القراءة» بتفتح صفحة الإعداد المعتمدة، و«عن التطبيق» آخر صف.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// الصف المفتوح: theme / font / bg / sound. null = كله مقفول.
  String? _open;

  void _refresh() => setState(() {});

  void _toggle(String id) => setState(() => _open = _open == id ? null : id);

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
                    NxGlassCard(
                      radius: Nx.rCard,
                      padding: const EdgeInsets.symmetric(
                          horizontal: Nx.cardPad, vertical: Nx.space4),
                      child: Column(
                        children: [
                          _row(
                            fg,
                            Icons.palette_rounded,
                            'الثيمات',
                            current.light ? 'فاتح' : 'غامق',
                            open: _open == 'theme',
                            onTap: () => _toggle('theme'),
                          ),
                          _divider(),
                          if (_open == 'theme') ...[
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 12, bottom: 8),
                              child: ThemeOptions(onChanged: _refresh),
                            ),
                            _divider(),
                          ],
                          _row(
                            fg,
                            Icons.text_fields_rounded,
                            'الخط',
                            '${fontLabelOf(font.id)} · '
                                '\u2066${(AppState.fontScale.value * 100).round()}٪\u2069',
                            open: _open == 'font',
                            onTap: () => _toggle('font'),
                          ),
                          _divider(),
                          if (_open == 'font') ...[
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 12, bottom: 8),
                              child: FontOptions(onChanged: _refresh),
                            ),
                            _divider(),
                          ],
                          _row(
                            fg,
                            Icons.wallpaper_rounded,
                            'الفيديو والخلفية',
                            current.label.replaceAll(' (فيديو)', ''),
                            open: _open == 'bg',
                            onTap: () => _toggle('bg'),
                          ),
                          _divider(),
                          if (_open == 'bg') ...[
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 12, bottom: 8),
                              child: BgOptions(onChanged: _refresh),
                            ),
                            _divider(),
                          ],
                          _row(
                            fg,
                            Icons.graphic_eq_rounded,
                            'الصوت',
                            ambientLabelOf(AppState.ambientId.value),
                            open: _open == 'sound',
                            onTap: () => _toggle('sound'),
                          ),
                          _divider(),
                          if (_open == 'sound') ...[
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 12, bottom: 8),
                              child: SoundOptions(onChanged: _refresh),
                            ),
                            _divider(),
                          ],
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
                          // «عن التطبيق» آخر صف في نفس الكارت.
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
    bool open = false,
    VoidCallback? onTap,
  }) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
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
          if (onTap != null && !chevron) ...[
            const SizedBox(width: 6),
            Icon(
              open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              size: 20,
              color: fg.withValues(alpha: 0.45),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return PressScale(onTap: onTap, child: row);
  }
}
