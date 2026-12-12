import '../entities/file_entry_entity.dart';
import '../entities/file_place_entity.dart';

abstract interface class FileBrowserSource {
  Future<List<FilePlaceEntity>> places();

  Future<List<FileEntryEntity>> list(String folder);

  Future<bool> folderExists(String path);

  Future<bool> exists(String path);

  Future<String> createFolder(String parent, String name);
}
