import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';

// Folders by path, each with its entries' names: one ending in / is a folder.
class FakeFileBrowserSource implements FileBrowserSource {
  FakeFileBrowserSource(this.folders);

  final Map<String, List<String>> folders;

  @override
  Future<List<FilePlaceEntity>> places() async => const [
    FilePlaceEntity(path: '/home', kind: FilePlaceKindEnum.home),
    FilePlaceEntity(path: '/home/music', kind: FilePlaceKindEnum.music),
  ];

  @override
  Future<List<FileEntryEntity>> list(String folder) async {
    final names = folders[folder];
    if (names == null) {
      throw StateError('Denied');
    }
    return [
      for (final name in names)
        FileEntryEntity(
          path: '$folder/${name.replaceAll('/', '')}',
          name: name.replaceAll('/', ''),
          isFolder: name.endsWith('/'),
          size: 1200,
        ),
    ];
  }

  @override
  Future<bool> folderExists(String path) async => folders.containsKey(path);

  @override
  Future<bool> exists(String path) async => folders.entries.any(
    (f) => f.value.any((name) => '${f.key}/$name' == path),
  );

  @override
  Future<String> createFolder(String parent, String name) async {
    final path = '$parent/$name';
    if (folders.containsKey(path)) {
      throw StateError('Already exists');
    }
    folders[parent] = [...folders[parent]!, '$name/'];
    folders[path] = [];
    return path;
  }
}
