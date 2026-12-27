import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/utils/common_prefix.dart';

void main() {
  test('common prefix of two names', () {
    expect(commonPrefix(['abcabc', 'abbbbb']), 'ab');
  });

  test('common prefix across more than two names', () {
    expect(commonPrefix(['漫画01', '漫画02', '漫画10']), '漫画');
  });

  test('identical names keep the full title', () {
    expect(commonPrefix(['同一本', '同一本']), '同一本');
  });

  test('no shared prefix returns empty', () {
    expect(commonPrefix(['alpha', 'beta']), '');
  });

  test('empty input returns empty', () {
    expect(commonPrefix(const []), '');
  });
}
