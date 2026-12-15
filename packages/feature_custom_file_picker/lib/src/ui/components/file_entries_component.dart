import 'package:flutter/material.dart';

import '../../domain/entities/file_entry_entity.dart';
import '../plugins/file_picker_plugin.dart';
import 'file_entry_component.dart';

class FileEntriesComponent extends StatelessWidget {
  const FileEntriesComponent({
    super.key,
    required this.entries,
    required this.isSelected,
    required this.plugins,
    required this.scroll,
    required this.several,
    required this.onSelect,
    required this.onToggle,
    required this.onActivate,
    this.sizeLabel,
  });

  final List<FileEntryEntity> entries;
  final bool Function(FileEntryEntity entry) isSelected;
  final List<FilePickerPlugin> plugins;
  final ScrollController scroll;
  final bool several;
  final ValueChanged<FileEntryEntity> onSelect;
  final ValueChanged<FileEntryEntity> onToggle;
  final ValueChanged<FileEntryEntity> onActivate;

  // What a row says the entry weighs, folders included. Without it, or where it
  // gives null, files show their own size and folders none.
  final String? Function(FileEntryEntity entry)? sizeLabel;

  static Key keyOf(FileEntryEntity entry) => GlobalObjectKey(entry);

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: scroll,
      child: ListView.builder(
        controller: scroll,
        padding: const EdgeInsets.all(8),
        itemCount: entries.length,
        itemBuilder: (context, i) {
          final entry = entries[i];
          return FileEntryComponent(
            key: keyOf(entry),
            entry: entry,
            selected: isSelected(entry),
            icon: plugins
                .map((p) => p.icon(context, entry))
                .nonNulls
                .firstOrNull,
            previews: [
              for (final plugin in plugins) ?plugin.preview(context, entry),
            ],
            onSelect: () => onSelect(entry),
            onActivate: () => onActivate(entry),
            sizeLabel: sizeLabel?.call(entry),
            onToggle: several ? () => onToggle(entry) : null,
          );
        },
      ),
    );
  }
}
