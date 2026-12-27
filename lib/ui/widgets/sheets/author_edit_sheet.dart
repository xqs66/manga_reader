import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/ui/widgets/sheets/author_edit_sheet_controller.dart';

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
  late final String _tag;
  late final AuthorEditSheetController controller;

  @override
  void initState() {
    super.initState();
    _tag = UniqueKey().toString();
    controller = Get.put(
      AuthorEditSheetController(
        mangaId: widget.mangaId,
        currentName: widget.currentName,
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<AuthorEditSheetController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthorEditSheetController>(
      tag: _tag,
      id: AuthorEditSheetController.bodyId,
      builder: (controller) {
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
                controller: controller.name,
                decoration: const InputDecoration(
                  hintText: AppStrings.enterAuthorName,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 180,
                child: ListView(
                  children: [
                    for (final author in controller.authors)
                      ListTile(
                        title: Text(author.name),
                        onTap: () => controller.save(author.name),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => controller.save(''),
                    child: const Text(AppStrings.clearAuthor),
                  ),
                  TextButton(
                    onPressed: controller.restore,
                    child: const Text(AppStrings.restoreAutoRecognition),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => controller.save(),
                    child: const Text(AppStrings.saveChanges),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
