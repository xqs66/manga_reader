import 'package:flutter/material.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';

class TagsPageState {
  final query = TextEditingController();
  List<TagCount> tags = [];
  int untagged = 0;
  bool sortByCount = true;
  bool searching = false;
  bool managing = false;
}
