import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/repository/metadata_repository_impl.dart';
import 'package:manga_reader/models/manga_author.dart';
import 'package:manga_reader/models/result.dart';

class AuthorEditSheet extends StatefulWidget {
  final String mangaId;
  final String? currentName;

  const AuthorEditSheet({super.key, required this.mangaId, this.currentName});

  static Future<bool> show({
    required String mangaId,
    String? currentName,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: Get.overlayContext!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: AuthorEditSheet(mangaId: mangaId, currentName: currentName),
      ),
    );
    return result == true;
  }

  @override
  State<AuthorEditSheet> createState() => _AuthorEditSheetState();
}

class _AuthorEditSheetState extends State<AuthorEditSheet> {
  late final TextEditingController _name;
  List<MangaAuthor> _authors = [];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.currentName ?? '');
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final result = await metadataRepo.allAuthors();
    if (result is Ok<List<MangaAuthor>> && mounted) {
      setState(() => _authors = result.value);
    }
  }

  Future<void> _save([String? name]) async {
    final saved = await metadataRepo.setManualAuthor(
      widget.mangaId,
      name ?? _name.text,
    );
    if (saved.isOk) {
      final refreshed = await metadataRepo.refreshLocalCaches();
      if (refreshed is Err<void>) {
        if (!mounted) return;
        Fluttertoast.showToast(msg: refreshed.message);
        return;
      }
    }
    _finish(saved);
  }

  Future<void> _restore() async {
    _finish(await metadataRepo.restoreAutoRecognition(widget.mangaId));
  }

  void _finish(Result<void> result) {
    if (!mounted) return;
    if (result is Err<void>) {
      Fluttertoast.showToast(msg: result.message);
      return;
    }
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const .vertical(top: .circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              AppStrings.selectAuthor,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              hintText: AppStrings.enterAuthorName,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            child: ListView(
              children: [
                for (final author in _authors)
                  ListTile(
                    title: Text(author.name),
                    onTap: () => _save(author.name),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: () => _save(''),
                child: const Text(AppStrings.clearAuthor),
              ),
              TextButton(
                onPressed: _restore,
                child: const Text(AppStrings.restoreAutoRecognition),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _save,
                child: const Text(AppStrings.saveChanges),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
