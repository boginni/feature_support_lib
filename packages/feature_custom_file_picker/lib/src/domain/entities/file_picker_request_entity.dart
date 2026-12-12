import 'package:feature_file_picker/feature_file_picker.dart';

import 'file_picker_mode_enum.dart';

class FilePickerRequestEntity {
  const FilePickerRequestEntity({
    required this.mode,
    this.types = const [],
    this.initialFolder,
    this.suggestedName,
    this.confirmLabel,
  });

  final FilePickerModeEnum mode;
  final List<FileTypeGroupEntity> types;
  final String? initialFolder;
  final String? suggestedName;
  final String? confirmLabel;
}
