import 'package:flutter/material.dart';
import 'package:manga_reader/models/author_rule.dart';
import 'package:manga_reader/models/recognition_result.dart';

class AuthorRecognitionPageState {
  List<AuthorRule> rules = [];
  final testInput = TextEditingController(text: '[青屿社 (林夏)] 海风邮局.cbz');
  RecognitionResult? testResult;
  int? testRuleId;
}
