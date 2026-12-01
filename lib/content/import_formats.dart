/// Parsers for the two directly readable index formats in the supplied source.
/// Neither file is XML. These parsers never decode or decrypt XLS/ORSO content.
class IndexedTitle {
  final int id;
  final String title;
  const IndexedTitle(this.id, this.title);
}

List<IndexedTitle> parseTitleIndex(String raw) {
  final result = <IndexedTitle>[];
  final ids = <int>{};
  for (final line in raw.split(RegExp(r'\r?\n'))) {
    if (line.trim().isEmpty) continue;
    final cut = line.indexOf('+');
    if (cut < 1) throw const FormatException('Missing title separator');
    final id = int.tryParse(line.substring(0, cut).trim());
    final title = line.substring(cut + 1).trim();
    if (id == null || id < 1 || title.isEmpty || !ids.add(id)) {
      throw const FormatException('Invalid or duplicate title id');
    }
    result.add(IndexedTitle(id, title));
  }
  return result;
}

class ReadingIndexDay {
  final String dateLabel;
  /// Raw reference codes only. Book mapping is not assumed to match Bible IDs.
  final List<List<String>> references;
  const ReadingIndexDay(this.dateLabel, this.references);
}

List<ReadingIndexDay> parseReadingIndex(String raw) {
  final days = <ReadingIndexDay>[];
  String? date;
  final refs = <List<String>>[];
  void finish() {
    if (date == null) return;
    days.add(ReadingIndexDay(date!, List.unmodifiable(refs)));
    date = null;
    refs.clear();
  }
  for (final input in raw.split(RegExp(r'\r?\n'))) {
    final line = input.trim();
    if (line.isEmpty || line == '+') continue;
    if (line == '+++') { finish(); continue; }
    if (!line.contains('+')) {
      finish();
      date = line;
      continue;
    }
    if (date == null) throw const FormatException('Reference without date');
    final fields = line.split('+');
    if (fields.length < 2 || fields.first.isEmpty) {
      throw const FormatException('Invalid reading reference');
    }
    refs.add(List.unmodifiable(fields));
  }
  finish();
  return days;
}
