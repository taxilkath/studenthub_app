import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../l10n/app_localizations.dart';
import '../network/api_client.dart';
import '../theme/brand_colors.dart';

/// "2.4 MB", "830 KB".
String fileSize(int bytes) {
  if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  if (bytes >= 1024) return '${(bytes / 1024).round()} KB';
  return '$bytes B';
}

/// A file on the server; tapping downloads it with the session and opens it in the phone's app for it.
class FileChip extends ConsumerStatefulWidget {
  const FileChip({
    required this.name,
    required this.size,
    required this.path,
    this.isImage = false,
    this.onPrimary = false,
    super.key,
  });

  final String name;
  final int size;

  /// Where the server gives the file, e.g. `/api/v1/ticket_attachment/1/2/3`.
  final String path;
  final bool isImage;

  /// Drawn on the app colour (the student's own message).
  final bool onPrimary;

  @override
  ConsumerState<FileChip> createState() => _FileChipState();
}

class _FileChipState extends ConsumerState<FileChip> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).openFileFailed;
    setState(() => _opening = true);
    try {
      final directory = await getTemporaryDirectory();
      final safeName = widget.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final file = File('${directory.path}/${widget.path.hashCode.toUnsigned(32)}-$safeName');
      await ref.read(apiClientProvider).dio.download(widget.path, file.path);
      final result = await OpenFilex.open(file.path);
      if (result.type != ResultType.done) messenger.showSnackBar(SnackBar(content: Text(failed)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final foreground = widget.onPrimary ? Colors.white : BrandColors.ink;

    return Material(
      color: widget.onPrimary ? Colors.white.withValues(alpha: 0.15) : BrandColors.page,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: _open,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 20,
                child: _opening
                    ? CircularProgressIndicator(strokeWidth: 2, color: foreground)
                    : Icon(
                        widget.isImage ? Icons.image_outlined : Icons.insert_drive_file_outlined,
                        size: 20,
                        color: foreground,
                      ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: foreground, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
              const SizedBox(width: 6),
              Text(fileSize(widget.size), style: TextStyle(color: foreground.withValues(alpha: 0.7), fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
