import 'package:flutter/material.dart';
import 'package:manga_reader/core/constants/app_strings.dart';
import 'package:manga_reader/models/manga.dart';
import 'package:manga_reader/models/result.dart';

class RenameMangaDialog extends StatefulWidget {
  final String title;
  final String suffix;
  final Future<Result<Manga>> Function(String name) onRename;

  const RenameMangaDialog({
    super.key,
    required this.title,
    required this.suffix,
    required this.onRename,
  });

  @override
  State<RenameMangaDialog> createState() => _RenameMangaDialogState();
}

class _RenameMangaDialogState extends State<RenameMangaDialog> {
  late final _name = TextEditingController(text: widget.title);
  late final _focus = FocusNode()..addListener(_onFocus);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _name.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await widget.onRename(_name.text.trim());
      if (!mounted) return;
      if (result is Ok<Manga>) {
        Navigator.pop(context, result.value);
        return;
      }
      _error = result.errMessage;
    } catch (_) {
      _error = AppStrings.renameLocalFailed;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    final style = Theme.of(context).textTheme.bodyLarge;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: const Text(AppStrings.renameManga),
        content: InputDecorator(
          isFocused: _focus.hasFocus,
          isEmpty: _name.text.isEmpty,
          decoration: InputDecoration(
            labelText: AppStrings.originalName,
            alignLabelWithHint: true,
            helperText: widget.suffix.isEmpty
                ? AppStrings.renameFolderHint
                : AppStrings.renameFileHint,
            helperMaxLines: 3,
            errorText: _error,
            errorMaxLines: 4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _name,
                  focusNode: _focus,
                  autofocus: true,
                  readOnly: _busy,
                  minLines: 1,
                  maxLines: 4,
                  style: style,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (widget.suffix.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(widget.suffix, style: style),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: _busy || name.isEmpty || name == widget.title
                ? null
                : _submit,
            child: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
  }
}
