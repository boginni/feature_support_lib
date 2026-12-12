import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

class FilePathComponent extends StatelessWidget {
  const FilePathComponent({
    super.key,
    required this.folder,
    required this.onOpen,
  });

  final String folder;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final parts = p.split(folder);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const Icon(Icons.chevron_right, size: 16),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: i == parts.length - 1
                  ? null
                  : () => onOpen(p.joinAll(parts.take(i + 1))),
              child: Text(part),
            ),
          ],
        ],
      ),
    );
  }
}
