import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/file_entry_entity.dart';

class FileEntryComponent extends StatelessWidget {
  const FileEntryComponent({
    super.key,
    required this.entry,
    required this.selected,
    required this.icon,
    required this.previews,
    required this.onSelect,
    required this.onActivate,
    this.onToggle,
    this.sizeLabel,
  });

  final FileEntryEntity entry;
  final bool selected;
  final Widget? icon;
  final List<Widget> previews;
  final VoidCallback onSelect;
  final VoidCallback onActivate;

  // Only where several files are picked.
  final VoidCallback? onToggle;

  // Takes the place of the file's own size, and gives a folder one.
  final String? sizeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modified = entry.modified;
    final faint = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? theme.colorScheme.secondaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child:
                      // Tells a double click without holding the first one back, as
                      // onDoubleTap does.
                      RawGestureDetector(
                        behavior: HitTestBehavior.opaque,
                        gestures: {
                          SerialTapGestureRecognizer:
                              GestureRecognizerFactoryWithHandlers<
                                SerialTapGestureRecognizer
                              >(
                                SerialTapGestureRecognizer.new,
                                (recognizer) =>
                                    recognizer.onSerialTapUp = (tap) =>
                                        tap.count == 2
                                        ? onActivate()
                                        : onSelect(),
                              ),
                        },
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Row(
                              spacing: 12,
                              children: [
                                SizedBox.square(
                                  dimension: 24,
                                  child: icon ?? _usualIcon(theme),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (sizeLabel case final sizeLabel?)
                                  Text(sizeLabel, style: faint)
                                else if (!entry.isFolder)
                                  Text(_size(entry.size), style: faint),
                                if (modified != null)
                                  SizedBox(
                                    width: 88,
                                    child: Text(
                                      MaterialLocalizations.of(
                                        context,
                                      ).formatCompactDate(modified),
                                      textAlign: TextAlign.end,
                                      style: faint,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ),
                if (onToggle case final onToggle? when !entry.isFolder)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SizedBox.square(
                      dimension: 24,
                      child: Checkbox(
                        value: selected,
                        onChanged: (_) => onToggle(),
                      ),
                    ),
                  ),
              ],
            ),
            for (final preview in previews)
              Padding(
                padding: const EdgeInsets.only(left: 40, right: 12, bottom: 4),
                child: preview,
              ),
          ],
        ),
      ),
    );
  }

  Widget _usualIcon(ThemeData theme) => entry.isFolder
      ? Icon(Icons.folder, color: theme.colorScheme.primary)
      : Icon(
          Icons.insert_drive_file_outlined,
          color: theme.colorScheme.onSurfaceVariant,
        );

  static String _size(int bytes) {
    if (bytes < 1000) {
      return '$bytes B';
    }
    var size = bytes / 1000;
    for (final unit in ['kB', 'MB']) {
      if (size < 1000) {
        return '${size.toStringAsFixed(size < 10 ? 1 : 0)} $unit';
      }
      size /= 1000;
    }
    return '${size.toStringAsFixed(1)} GB';
  }
}
