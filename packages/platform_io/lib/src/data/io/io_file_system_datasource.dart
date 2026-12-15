import 'dart:io';
import 'dart:typed_data';

import '../../domain/contracts/file_system_datasource.dart';
import '../../domain/entities/file_kind_enum.dart';
import '../../domain/entities/file_stat_entity.dart';
import '../../domain/exceptions/local_file_exception.dart';

class IoFileSystemDatasource implements FileSystemDatasource {
  const IoFileSystemDatasource();

  @override
  bool get isWritable => true;

  @override
  Future<Uint8List> readBytes(String path) =>
      _guarded(path, () => File(path).readAsBytes());

  @override
  Future<String> readString(String path) =>
      _guarded(path, () => File(path).readAsString());

  @override
  Future<void> writeString(String path, String text) =>
      _guarded(path, () => File(path).writeAsString(text));

  @override
  bool fileExists(String path) => File(path).existsSync();

  @override
  bool folderExists(String path) => Directory(path).existsSync();

  @override
  FileStatEntity? stat(String path) {
    final found = FileStat.statSync(path);

    final kind = switch (found.type) {
      FileSystemEntityType.file => FileKindEnum.file,
      FileSystemEntityType.directory => FileKindEnum.folder,
      FileSystemEntityType.link => FileKindEnum.link,
      FileSystemEntityType.notFound => null,
      _ => FileKindEnum.other,
    };

    return kind == null
        ? null
        : FileStatEntity(
            kind: kind,
            size: found.size,
            modified: found.modified,
          );
  }

  @override
  Future<void> createFolder(String path) =>
      _guarded(path, () => Directory(path).create(recursive: true));

  @override
  List<String> listFolder(String path) {
    try {
      return [for (final found in Directory(path).listSync()) found.path];
    } on FileSystemException catch (e) {
      throw LocalFileException(e.message, path: e.path ?? path);
    }
  }

  @override
  Future<void> copyFile(String from, String to) =>
      _guarded(from, () => File(from).copy(to));

  @override
  Future<void> rename(String from, String to) => _guarded(
    from,
    () => FileSystemEntity.isDirectorySync(from)
        ? Directory(from).rename(to)
        : File(from).rename(to),
  );

  @override
  Future<void> deleteFile(String path) =>
      _guarded(path, () => File(path).delete());

  @override
  Future<void> deleteFolder(String path) =>
      _guarded(path, () => Directory(path).delete(recursive: true));

  @override
  Future<void> setLastModified(String path, DateTime time) =>
      _guarded(path, () => File(path).setLastModified(time));

  @override
  String parentOf(String path) => File(path).parent.path;

  @override
  String absolute(String path) => File(path).absolute.path;

  @override
  String join(String folder, String name) =>
      '$folder${Platform.pathSeparator}$name';

  static Future<T> _guarded<T>(String path, Future<T> Function() work) async {
    try {
      return await work();
    } on FileSystemException catch (e) {
      throw LocalFileException(e.message, path: e.path ?? path);
    }
  }
}
