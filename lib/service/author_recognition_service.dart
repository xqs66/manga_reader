import 'dart:async';
import 'dart:isolate';

import 'package:manga_reader/core/constants/author_rule_defaults.dart';
import 'package:manga_reader/models/author_rule.dart';
import 'package:manga_reader/models/recognition_result.dart';
import 'package:path/path.dart' as p;

class AuthorRecognitionService {
  static const matchTimeout = Duration(milliseconds: 800);
  static const batchTimeout = Duration(seconds: 8);

  String recognitionInput(String pathOrName) {
    var name = p.basename(pathOrName);
    final lower = name.toLowerCase();
    for (final ext in const ['.zip', '.cbz', '.epub']) {
      if (lower.endsWith(ext)) {
        return name.substring(0, name.length - ext.length);
      }
    }
    return name;
  }

  String? validatePattern(String pattern) {
    try {
      RegExp(pattern);
    } catch (_) {
      return '正则语法错误';
    }
    if (!pattern.contains('(?<author>')) {
      return '缺少 author 捕获组';
    }
    return null;
  }

  Future<RecognitionResult> match(
    String pathOrName,
    List<AuthorRule> rules, {
    int? onlyRuleId,
  }) async {
    final input = recognitionInput(pathOrName);
    final payload = [
      for (final rule in rules)
        if (onlyRuleId == null || rule.id == onlyRuleId)
          {
            'id': rule.id,
            'name': rule.name,
            'pattern': rule.pattern,
            'enabled': onlyRuleId != null ? true : rule.enabled,
          },
    ];
    try {
      final raw = await _runIsolate({
        'input': input,
        'rules': payload,
      }, matchTimeout);
      if (raw == null) {
        return RecognitionResult(title: input);
      }
      if (raw['error'] != null) {
        return RecognitionResult(error: raw['error'] as String);
      }
      return RecognitionResult(
        author: raw['author'] as String?,
        circle: _emptyToNull(raw['circle'] as String?),
        title: _emptyToNull(raw['title'] as String?) ?? input,
        ruleId: raw['ruleId'] as int?,
        ruleName: raw['ruleName'] as String?,
      );
    } on TimeoutException {
      return const RecognitionResult(error: '识别超时');
    } catch (e) {
      return RecognitionResult(error: e.toString());
    }
  }

  Future<List<RecognitionResult>> matchAll(
    List<String> pathOrNames,
    List<AuthorRule> rules,
  ) async {
    final payload = [
      for (final rule in rules)
        {
          'id': rule.id,
          'name': rule.name,
          'pattern': rule.pattern,
          'enabled': rule.enabled,
        },
    ];
    final inputs = [for (final item in pathOrNames) recognitionInput(item)];
    try {
      final raw = await _runIsolate({
        'inputs': inputs,
        'rules': payload,
      }, batchTimeout);
      final list = raw?['results'];
      if (list is! List || list.length != inputs.length) {
        throw StateError(raw?['error']?.toString() ?? '识别结果不完整');
      }
      return [
        for (var i = 0; i < inputs.length; i++)
          _fromRaw(list[i] as Map?, inputs[i]),
      ];
    } on TimeoutException {
      return [for (final _ in inputs) const RecognitionResult(error: '识别超时')];
    } catch (e) {
      return [for (final _ in inputs) RecognitionResult(error: e.toString())];
    }
  }

  RecognitionResult _fromRaw(Map? raw, String input) {
    if (raw == null) return RecognitionResult(title: input);
    if (raw['error'] != null) {
      return RecognitionResult(error: raw['error'] as String);
    }
    return RecognitionResult(
      author: raw['author'] as String?,
      circle: _emptyToNull(raw['circle'] as String?),
      title: _emptyToNull(raw['title'] as String?) ?? input,
      ruleId: raw['ruleId'] as int?,
      ruleName: raw['ruleName'] as String?,
    );
  }

  Future<Map<String, dynamic>?> _runIsolate(
    Map<String, dynamic> message,
    Duration timeout,
  ) async {
    final receive = ReceivePort();
    final isolate = await Isolate.spawn(_isolateEntry, receive.sendPort);
    try {
      final sendPort = await receive.first as SendPort;
      final reply = ReceivePort();
      sendPort.send({...message, 'replyTo': reply.sendPort});
      final result = await reply.first.timeout(timeout);
      reply.close();
      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }
      return null;
    } finally {
      receive.close();
      isolate.kill(priority: Isolate.immediate);
    }
  }

  String? _emptyToNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

final authorRecognitionService = AuthorRecognitionService();

void _isolateEntry(SendPort handshake) {
  final port = ReceivePort();
  handshake.send(port.sendPort);
  port.listen((message) {
    final map = Map<String, dynamic>.from(message as Map);
    final replyTo = map['replyTo'] as SendPort;
    try {
      final rules = (map['rules'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (map.containsKey('inputs')) {
        final inputs = (map['inputs'] as List).cast<String>();
        replyTo.send({
          'results': [for (final input in inputs) _matchOne(input, rules)],
        });
      } else {
        replyTo.send(
          _matchOne(map['input'] as String, rules) ?? <String, dynamic>{},
        );
      }
    } catch (e) {
      replyTo.send({'error': e.toString()});
    }
  });
}

Map<String, dynamic>? _matchOne(
  String input,
  List<Map<String, dynamic>> rules,
) {
  for (final rule in rules) {
    if (rule['enabled'] != true) continue;
    try {
      final match = RegExp(rule['pattern'] as String).firstMatch(input);
      if (match == null) continue;
      String? named(String name) {
        try {
          return match.namedGroup(name);
        } catch (_) {
          return null;
        }
      }

      final author = named('author')?.trim();
      if (author == null || author.isEmpty) continue;
      return {
        'author': author,
        'circle': named('circle'),
        'title': named('title'),
        'ruleId': rule['id'],
        'ruleName': rule['name'],
      };
    } catch (_) {
      continue;
    }
  }
  return null;
}

/// Used by tests that want to skip isolate overhead for built-in patterns.
RecognitionResult matchRulesSync(String input, List<AuthorRule> rules) {
  final raw = _matchOne(input, [
    for (final rule in rules)
      {
        'id': rule.id,
        'name': rule.name,
        'pattern': rule.pattern,
        'enabled': rule.enabled,
      },
  ]);
  if (raw == null) {
    return RecognitionResult(title: input);
  }
  return RecognitionResult(
    author: raw['author'] as String?,
    circle: raw['circle'] as String?,
    title: raw['title'] as String?,
    ruleId: raw['ruleId'] as int?,
    ruleName: raw['ruleName'] as String?,
  );
}

int get currentRecognitionVersion => AuthorRuleDefaults.recognitionVersion;
