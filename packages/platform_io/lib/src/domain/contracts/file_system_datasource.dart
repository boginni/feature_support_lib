import 'dart:typed_data';

import '../../data/this_platform.dart'
    if (dart.library.io) '../../data/io/this_platform_io.dart'
    if (dart.library.js_interop) '../../data/web/this_platform_web.dart'
    as this_platform;
import '../entities/file_stat_entity.dart';

/// Paths as the platform writes them. Every failure is a LocalFileException.
abstract interface class FileSystemDatasource {
  static FileSystemDatasource forThisPlatform() => this_platform.fileSystem();

  /// Whether files can be written, copied and listed, not only read.
  bool get isWritable;

  Future<Uint8List> readBytes(String path);

  Future<String> readString(String path);

  Future<void> writeString(String path, String text);

  bool fileExists(String path);

  bool folderExists(String path);

  /// Null when nothing is there, a link to nothing included.
  FileStatEntity? stat(String path);

  /// With the folders above it.
  Future<void> createFolder(String path);

  /// The paths of what the folder holds.
  List<String> listFolder(String path);

  Future<void> copyFile(String from, String to);

  /// A file or a folder.
  Future<void> rename(String from, String to);

  Future<void> deleteFile(String path);

  /// With all it holds.
  Future<void> deleteFolder(String path);

  Future<void> setLastModified(String path, DateTime time);

  String parentOf(String path);

  String absolute(String path);

  String join(String folder, String name);
}
