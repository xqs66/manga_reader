import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/constants/author_rule_defaults.dart';
import 'package:manga_reader/models/author_rule.dart';
import 'package:manga_reader/service/author_recognition_service.dart';

AuthorRule _rule(int id, String name, String pattern, int priority) => AuthorRule(
      id: id,
      name: name,
      pattern: pattern,
      priority: priority,
      enabled: true,
      isBuiltIn: true,
    );

void main() {
  final rules = [
    _rule(1, AuthorRuleDefaults.circleAuthorName, AuthorRuleDefaults.circleAuthorPattern, 1),
    _rule(2, AuthorRuleDefaults.authorName, AuthorRuleDefaults.authorPattern, 2),
  ];
  final service = AuthorRecognitionService();

  test('built-in rules parse author, circle and title', () {
    final cases = <String, (String?, String?, String?)>{
      '[林夏] 海风邮局': ('林夏', null, '海风邮局'),
      '[青屿社 (林夏)] 海风邮局': ('林夏', '青屿社', '海风邮局'),
      '【青屿社（林夏）】海风邮局': ('林夏', '青屿社', '海风邮局'),
      '[林夏]海风邮局': ('林夏', null, '海风邮局'),
      '海风邮局': (null, null, '海风邮局'),
    };
    for (final entry in cases.entries) {
      final result = matchRulesSync(entry.key, rules);
      expect(result.author, entry.value.$1, reason: entry.key);
      expect(result.circle, entry.value.$2, reason: entry.key);
      if (entry.value.$1 != null) {
        expect(result.title?.trim(), entry.value.$3, reason: entry.key);
      }
    }
  });

  test('recognition input strips archive extensions', () {
    expect(service.recognitionInput('[林夏] 海风邮局.cbz'), '[林夏] 海风邮局');
    expect(service.recognitionInput('海风邮局.epub'), '海风邮局');
  });

  test('custom rule validation requires author group', () {
    expect(service.validatePattern(r'^(?<title>.+)$'), isNotNull);
    expect(service.validatePattern(r'^(?<author>.+)$'), isNull);
    expect(service.validatePattern('['), isNotNull);
  });

  test('isolate match uses enabled rules in order', () async {
    final result = await service.match('[林夏] 海风邮局.cbz', rules);
    expect(result.author, '林夏');
    expect(result.title, '海风邮局');
    expect(result.ruleName, AuthorRuleDefaults.authorName);
  });

  test('unmatched titles keep the original name', () async {
    final disabled = [
      for (final rule in rules)
        AuthorRule(
          id: rule.id,
          name: rule.name,
          pattern: rule.pattern,
          priority: rule.priority,
          enabled: false,
          isBuiltIn: true,
        ),
    ];
    final result = await service.match('[林夏] 海风邮局.cbz', disabled);
    expect(result.matched, isFalse);
    expect(result.title, '[林夏] 海风邮局');
    final edition = await service.match('[完整版] 海风邮局', const []);
    expect(edition.title, '[完整版] 海风邮局');
  });

  test('circle rule does not span multiple bracket groups', () {
    final result = matchRulesSync('[社团] extra (作者)] 书名', [rules.first]);
    expect(result.matched, isFalse);
    expect(result.circle, isNull);
  });
}
