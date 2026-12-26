import 'package:flutter/material.dart';
import 'package:manga_reader/core/repository/metadata_repository.dart';

class AuthorsPageState {
  final query = TextEditingController();
  List<AuthorCount> authors = [];
  int unidentified = 0;
  bool sortByCount = false;
  bool searching = false;
}
