String commonPrefix(Iterable<String> values) {
  final names = values.toList();
  if (names.isEmpty) return '';
  final first = names.first.runes.toList();
  var length = first.length;
  for (final name in names.skip(1)) {
    final runes = name.runes.toList();
    var i = 0;
    while (i < length && i < runes.length && first[i] == runes[i]) {
      i++;
    }
    length = i;
    if (length == 0) return '';
  }
  return String.fromCharCodes(first.take(length)).trimRight();
}
