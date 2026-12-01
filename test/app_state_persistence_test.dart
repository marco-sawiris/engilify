import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
  });

  test('saved reading position and verse survive preference reload', () async {
    AppState.saveReading('مرقس', 3, 12);
    expect(AppState.lastBook, 'مرقس');
    expect(AppState.lastChapter, 3);
    expect(AppState.savedVerseFor('مرقس', 3), 12);
    expect(AppState.savedVerseFor('مرقس', 4), 0);

    await AppState.prefs.reload();
    expect(AppState.prefs.getString('lastBook'), 'مرقس');
    expect(AppState.prefs.getInt('lastChapter'), 3);
    expect(AppState.prefs.getString('lastVerseKey'), 'مرقس|3|12');
  });

  test('bookmarks and read-chapter indexes retain their original keys', () async {
    AppState.toggleBookmark('مرقس|3');
    AppState.markRead(40, 3);
    await Future<void>.delayed(Duration.zero);

    await AppState.prefs.reload();
    expect(AppState.prefs.getStringList('bookmarks'), ['مرقس|3']);
    expect(AppState.prefs.getStringList('readChapters'), contains('40:3'));
    expect(AppState.isRead(40, 3), isTrue);
  });
}
