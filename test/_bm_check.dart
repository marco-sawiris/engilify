import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('bookmarks persist', () async {
    SharedPreferences.setMockInitialValues({});
    await Bible.load();
    await AppState.init();
    print('before: ${AppState.bookmarks}');
    AppState.toggleBookmark('مرقس 1');
    print('after add: ${AppState.bookmarks}');
    print('isBookmarked: ${AppState.isBookmarked('مرقس 1')}');
    final prefs = await SharedPreferences.getInstance();
    print('stored: ${prefs.getStringList('bookmarks')}');
    // إعادة تحميل زي ما التطبيق بيعمل عند الفتح
    AppState.bookmarks = [];
    await AppState.init();
    print('after re-init: ${AppState.bookmarks}');
    // ترجمة تانية
    Bible.setTranslation(kTransOnav);
    print('onav indexOfBook مرقس = ${Bible.indexOfBook('مرقس')}');
    print('onav isBookmarked: ${AppState.isBookmarked('مرقس 1')}');
    Bible.setTranslation(kTransVd);
    AppState.toggleBookmark('مرقس 1');
    print('after remove: ${AppState.bookmarks}');
  });
}
