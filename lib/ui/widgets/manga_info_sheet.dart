import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/core/utils/file_util.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/manga_tag.dart';
import 'package:manga_reader/models/result.dart';
import 'package:manga_reader/settings/metadata_setting.dart';
import 'package:manga_reader/ui/widgets/dialogs/rename_manga_dialog.dart';
import 'package:manga_reader/ui/widgets/manga_info_sheet_controller.dart';
import 'package:manga_reader/ui/widgets/sheets/author_edit_sheet.dart';
import 'package:manga_reader/ui/widgets/manga_info_tags.dart';
import 'package:manga_reader/ui/widgets/sheets/tag_picker_sheet.dart';
import 'package:manga_reader/ui/widgets/tag_chip.dart';

class MangaInfoSheet extends StatefulWidget {
  final Manga manga;
  final bool readOnly;
  final Future<Result<Manga>> Function(String name)? onRename;
  final ValueChanged<MangaTag>? onTagTap;

  const MangaInfoSheet({
    super.key,
    required this.manga,
    this.readOnly = false,
    this.onRename,
    this.onTagTap,
  });

  static Future<void> show({
    required Manga manga,
    bool readOnly = false,
    Future<Result<Manga>> Function(String name)? onRename,
    ValueChanged<MangaTag>? onTagTap,
  }) {
    return showModalBottomSheet<void>(
      context: Get.overlayContext!,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ClipRRect(
          borderRadius: const .only(
            topLeft: .circular(16),
            topRight: .circular(16),
          ),
          child: MangaInfoSheet(
            manga: manga,
            readOnly: readOnly,
            onRename: onRename,
            onTagTap: onTagTap,
          ),
        ),
      ),
    );
  }

  @override
  State<MangaInfoSheet> createState() => _MangaInfoSheetState();
}

class _MangaInfoSheetState extends State<MangaInfoSheet> {
  late final String _tag;
  late final MangaInfoSheetController controller;

  @override
  void initState() {
    super.initState();
    _tag = UniqueKey().toString();
    controller = Get.put(
      MangaInfoSheetController(
        manga: widget.manga,
        readOnly: widget.readOnly,
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<MangaInfoSheetController>(tag: _tag);
    super.dispose();
  }

  Future<void> _editOriginalName() async {
    final renamed = await showDialog<Manga>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RenameMangaDialog(
        title: controller.manga.title,
        suffix: controller.archiveSuffix,
        onRename: widget.onRename!,
      ),
    );
    if (mounted && renamed != null) controller.applyRename(renamed);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MangaInfoSheetController>(
      tag: _tag,
      id: MangaInfoSheetController.bodyId,
      builder: (controller) => _buildBody(context, controller),
    );
  }

  Widget _buildBody(BuildContext context, MangaInfoSheetController controller) {
    final manga = controller.manga;
    final typeName = controller.isEpub
        ? AppStrings.epubType
        : controller.isArchive
        ? AppStrings.zipType
        : AppStrings.folderType;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? const Color(0xFFE0E0E0)
        : const Color(0xFF1A1A1A);
    final subtitleColor = isDark
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF757575);
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final title = manga.displayTitle(
      showOriginalName: metadataSetting.showOriginalName,
    );
    final tags = manga.metadata?.tags ?? const <MangaTag>[];
    final circle = manga.metadata?.circle;

    return Container(
      color: bgColor,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black12,
                        borderRadius: .circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.mangaInfo,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    AppStrings.authors,
                    manga.authorName ?? AppStrings.unidentifiedAuthor,
                    textColor,
                    subtitleColor,
                    trailing: widget.readOnly
                        ? null
                        : const Icon(Icons.chevron_right_rounded, size: 18),
                    onTap: widget.readOnly
                        ? null
                        : () async {
                            final changed = await AuthorEditSheet.show(
                              mangaId: manga.id.value,
                              currentName: manga.authorName,
                            );
                            if (changed) await controller.afterEdit();
                          },
                  ),
                  if (circle != null && circle.isNotEmpty) ...[
                    _buildDivider(isDark),
                    _buildInfoRow(
                      AppStrings.circle,
                      circle,
                      textColor,
                      subtitleColor,
                    ),
                  ],
                  _buildDivider(isDark),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 72,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              AppStrings.tags,
                              style: TextStyle(
                                fontSize: 14,
                                color: subtitleColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: tags.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    AppStrings.noTagsYet,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: subtitleColor,
                                    ),
                                  ),
                                )
                              : MangaInfoTags(
                                  tags: tags,
                                  overflowColor: subtitleColor,
                                  onTagTap: widget.onTagTap,
                                ),
                        ),
                        if (!widget.readOnly) ...[
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () async {
                              final changed = await TagPickerSheet.show([
                                manga.id.value,
                              ]);
                              if (changed) await controller.afterEdit();
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              minimumSize: const Size(0, TagChip.defaultHeight),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                            child: const Text(AppStrings.edit),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _buildDivider(isDark),
                  _buildInfoRow(
                    AppStrings.originalName,
                    manga.title,
                    textColor,
                    subtitleColor,
                    maxLines: 0,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!widget.readOnly && widget.onRename != null)
                          _buildNameAction(
                            tooltip: AppStrings.renameManga,
                            onPressed: _editOriginalName,
                            icon: Icons.edit_outlined,
                            color: subtitleColor,
                          ),
                        if (!widget.readOnly && widget.onRename != null)
                          const SizedBox(width: 8),
                        _buildNameAction(
                          tooltip: AppStrings.copy,
                          onPressed: () => FileUtil.copyMangaName(manga.title),
                          icon: Icons.copy_rounded,
                          color: subtitleColor,
                        ),
                      ],
                    ),
                  ),
                  if (manga.metadata?.matchedRuleName != null) ...[
                    _buildDivider(isDark),
                    _buildInfoRow(
                      AppStrings.recognitionSource,
                      manga.metadata!.matchedRuleName!,
                      textColor,
                      subtitleColor,
                    ),
                  ],
                  _buildDivider(isDark),
                  _buildInfoRow(
                    AppStrings.type,
                    typeName,
                    textColor,
                    subtitleColor,
                  ),
                  _buildDivider(isDark),
                  _buildInfoRow(
                    AppStrings.pageCount,
                    AppStrings.pageCountLabel(manga.pageCount),
                    textColor,
                    subtitleColor,
                  ),
                  _buildDivider(isDark),
                  _buildInfoRow(
                    AppStrings.size,
                    FileUtil.formatFileSize(manga.size),
                    textColor,
                    subtitleColor,
                  ),
                  _buildDivider(isDark),
                  _buildInfoRow(
                    AppStrings.readingProgress,
                    AppStrings.pageIndicator(
                      manga.lastReadPage,
                      manga.pageCount,
                    ),
                    textColor,
                    subtitleColor,
                  ),
                  _buildDivider(isDark),
                  _buildInfoRow(
                    AppStrings.lastRead,
                    manga.lastReadTime != null
                        ? _formatTime(manga.lastReadTime!)
                        : AppStrings.noData,
                    textColor,
                    subtitleColor,
                  ),
                  _buildDivider(isDark),
                  _buildInfoRow(
                    AppStrings.group,
                    manga.groupName,
                    textColor,
                    subtitleColor,
                  ),
                  _buildDivider(isDark),
                  _buildInfoRow(
                    AppStrings.path,
                    manga.path,
                    textColor,
                    subtitleColor,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 1) return AppStrings.justNow;
    if (diff.inMinutes < 60) return AppStrings.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return AppStrings.hoursAgo(diff.inHours);
    if (diff.inDays < 7) return AppStrings.daysAgo(diff.inDays);
    return '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
  }

  Widget _buildDivider(bool isDark) {
    return Divider(height: 1, color: isDark ? Colors.white12 : Colors.black12);
  }

  Widget _buildNameAction({
    required String tooltip,
    required VoidCallback onPressed,
    required IconData icon,
    required Color color,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: const Size(28, 28),
      ),
      icon: Icon(icon, size: 18, color: color),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    Color textColor,
    Color subtitleColor, {
    int maxLines = 1,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: maxLines != 1
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 72,
              child: Text(
                label,
                style: TextStyle(fontSize: 14, color: subtitleColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                style: TextStyle(fontSize: 14, color: textColor),
                maxLines: maxLines == 0 ? null : maxLines,
                softWrap: maxLines != 1,
                overflow: maxLines == 1
                    ? TextOverflow.ellipsis
                    : TextOverflow.clip,
              ),
            ),
            if (trailing != null) const SizedBox(width: 8),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}
