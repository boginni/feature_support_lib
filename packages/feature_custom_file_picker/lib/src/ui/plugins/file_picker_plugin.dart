import 'package:flutter/widgets.dart';

import '../../domain/entities/file_entry_entity.dart';

// What a feature adds to the picker's rows. The first plugin with an answer for
// an entry gives its icon; every plugin with one adds its preview.
abstract class FilePickerPlugin {
  const FilePickerPlugin();

  // Called with all that a folder holds each time one is shown. The rows are
  // already on screen, and are drawn again when it completes: what takes time to
  // know is read here, so that icon and preview answer at once.
  Future<void> folderShown(List<FileEntryEntity> entries) async {}

  Widget? icon(BuildContext context, FileEntryEntity entry) => null;

  Widget? preview(BuildContext context, FileEntryEntity entry) => null;

  void closed() {}
}
