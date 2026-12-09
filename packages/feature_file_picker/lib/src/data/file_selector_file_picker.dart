import 'package:file_selector/file_selector.dart';

import '../domain/contracts/file_picker.dart';
import '../domain/entities/file_type_group_entity.dart';
import '../domain/entities/picked_file_entity.dart';

class FileSelectorFilePicker implements FilePicker {
  const FileSelectorFilePicker();

  @override
  Future<PickedFileEntity?> pickFile({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? confirmLabel,
  }) async {
    final file = await openFile(
      acceptedTypeGroups: _typeGroups(types),
      initialDirectory: initialDirectory,
      confirmButtonText: confirmLabel,
    );

    return file == null ? null : _picked(file);
  }

  @override
  Future<List<PickedFileEntity>> pickFiles({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? confirmLabel,
  }) async {
    final files = await openFiles(
      acceptedTypeGroups: _typeGroups(types),
      initialDirectory: initialDirectory,
      confirmButtonText: confirmLabel,
    );

    return [for (final file in files) _picked(file)];
  }

  @override
  Future<String?> pickDirectory({
    String? initialDirectory,
    String? confirmLabel,
  }) => getDirectoryPath(
    initialDirectory: initialDirectory,
    confirmButtonText: confirmLabel,
    canCreateDirectories: true,
  );

  @override
  Future<String?> pickSaveLocation({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? suggestedName,
    String? confirmLabel,
  }) async {
    final location = await getSaveLocation(
      acceptedTypeGroups: _typeGroups(types),
      initialDirectory: initialDirectory,
      suggestedName: suggestedName,
      confirmButtonText: confirmLabel,
      canCreateDirectories: true,
    );

    return location?.path;
  }

  static List<XTypeGroup> _typeGroups(List<FileTypeGroupEntity> types) => [
    for (final type in types)
      XTypeGroup(label: type.label, extensions: type.extensions),
  ];

  static PickedFileEntity _picked(XFile file) =>
      PickedFileEntity(path: file.path, name: file.name);
}
