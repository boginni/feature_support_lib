import 'package:flutter/material.dart';

import '../entities/file_picker_texts_entity.dart';

class FileNewFolderComponent extends StatelessWidget {
  const FileNewFolderComponent({
    super.key,
    required this.name,
    required this.failed,
    required this.texts,
    required this.onCreate,
    required this.onCancel,
  });

  final TextEditingController name;
  final bool failed;
  final FilePickerTextsEntity texts;
  final VoidCallback onCreate;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Expanded(
            child: TextField(
              controller: name,
              autofocus: true,
              onSubmitted: (_) => onCreate(),
              decoration: InputDecoration(
                isDense: true,
                border: const OutlineInputBorder(),
                labelText: texts.folderName,
                errorText: failed ? texts.couldNotCreateFolder : null,
              ),
            ),
          ),
          TextButton(onPressed: onCancel, child: Text(texts.cancel)),
          FilledButton.tonal(onPressed: onCreate, child: Text(texts.create)),
        ],
      ),
    );
  }
}
