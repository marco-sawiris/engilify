import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/content/liturgy_content.dart';
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('days', () async {
    final d = await LiturgyContent.days();
    for (final x in d) print('${x.title} | pages=${x.pages} paras=${x.paragraphs} file=${x.file}');
  });
}
