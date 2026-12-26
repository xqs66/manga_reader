import 'package:lpinyin/lpinyin.dart';

String authorIndexLetter(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '#';
  final first = trimmed.substring(0, 1);
  if (RegExp(r'[A-Za-z]').hasMatch(first)) return first.toUpperCase();
  try {
    final pinyin = PinyinHelper.getFirstWordPinyin(trimmed);
    if (pinyin.isNotEmpty && RegExp(r'[A-Za-z]').hasMatch(pinyin[0])) {
      return pinyin[0].toUpperCase();
    }
  } catch (_) {}
  return '#';
}
