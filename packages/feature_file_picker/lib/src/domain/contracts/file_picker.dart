import '../entities/file_type_group_entity.dart';
import '../entities/picked_file_entity.dart';

abstract interface class FilePicker {
  Future<PickedFileEntity?> pickFile({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? confirmLabel,
  });

  Future<List<PickedFileEntity>> pickFiles({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? confirmLabel,
  });

  Future<String?> pickDirectory({
    String? initialDirectory,
    String? confirmLabel,
  });

  Future<String?> pickSaveLocation({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? suggestedName,
    String? confirmLabel,
  });
}
