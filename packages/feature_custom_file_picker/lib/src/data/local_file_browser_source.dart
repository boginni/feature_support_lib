import 'package:path/path.dart' as p;
import 'package:platform_io/platform_io.dart';

import '../domain/contracts/file_browser_source.dart';
import '../domain/entities/file_entry_entity.dart';
import '../domain/entities/file_place_entity.dart';
import '../domain/entities/file_place_kind_enum.dart';
import 'xdg_user_dirs.dart';

class LocalFileBrowserSource implements FileBrowserSource {
  const LocalFileBrowserSource({this.files, this.host, this.background});

  /// Each null for this platform's.
  final FileSystemDatasource? files;
  final HostPlatformDatasource? host;
  final BackgroundWorkDatasource? background;

  FileSystemDatasource get _disk =>
      files ?? FileSystemDatasource.forThisPlatform();

  HostPlatformDatasource get _platform =>
      host ?? HostPlatformDatasource.forThisPlatform();

  BackgroundWorkDatasource get _worker =>
      background ?? BackgroundWorkDatasource.forThisPlatform();

  @override
  Future<List<FilePlaceEntity>> places() {
    final disk = _disk;
    final platform = _platform.platform;
    final environment = _platform.environment;

    return _worker.run(() => _places(disk, platform, environment));
  }

  @override
  Future<List<FileEntryEntity>> list(String folder) {
    final disk = _disk;

    return _worker.run(() => _list(disk, folder));
  }

  @override
  Future<bool> folderExists(String path) async => _disk.folderExists(path);

  @override
  Future<bool> exists(String path) async => _disk.stat(path) != null;

  @override
  Future<String> createFolder(String parent, String name) async {
    final path = p.join(parent, name);
    if (await exists(path)) {
      throw LocalFileException('Already exists', path: path);
    }
    await _disk.createFolder(path);
    return path;
  }

  static List<FileEntryEntity> _list(FileSystemDatasource disk, String folder) {
    final entries = <FileEntryEntity>[];
    for (final found in disk.listFolder(folder)) {
      final stat = disk.stat(found);
      // A link to nothing.
      if (stat == null) {
        continue;
      }
      entries.add(
        FileEntryEntity(
          path: found,
          name: p.basename(found),
          isFolder: stat.kind == FileKindEnum.folder,
          size: stat.size,
          modified: stat.modified,
        ),
      );
    }
    return entries;
  }

  static Future<List<FilePlaceEntity>> _places(
    FileSystemDatasource disk,
    HostPlatformEnum platform,
    Map<String, String> environment,
  ) async {
    final home = environment['HOME'] ?? environment['USERPROFILE'];
    final places = <FilePlaceEntity>[];
    if (home != null) {
      final config = p.join(
        environment['XDG_CONFIG_HOME'] ?? p.join(home, '.config'),
        'user-dirs.dirs',
      );
      final named = disk.fileExists(config)
          ? XdgUserDirs.parse(await disk.readString(config), home: home)
          : const <FilePlaceKindEnum, String>{};
      const usual = {
        FilePlaceKindEnum.desktop: 'Desktop',
        FilePlaceKindEnum.documents: 'Documents',
        FilePlaceKindEnum.downloads: 'Downloads',
        FilePlaceKindEnum.music: 'Music',
        FilePlaceKindEnum.pictures: 'Pictures',
      };
      places
        ..add(FilePlaceEntity(path: home, kind: FilePlaceKindEnum.home))
        ..addAll([
          for (final MapEntry(key: kind, value: name) in usual.entries)
            FilePlaceEntity(
              path: named[kind] ?? p.join(home, name),
              kind: kind,
            ),
          FilePlaceEntity(
            path:
                named[FilePlaceKindEnum.videos] ??
                p.join(
                  home,
                  platform == HostPlatformEnum.macos ? 'Movies' : 'Videos',
                ),
            kind: FilePlaceKindEnum.videos,
          ),
        ]);
    }
    places.addAll([
      for (final path in _devices(disk, platform, environment['USER']))
        FilePlaceEntity(path: path, kind: FilePlaceKindEnum.device),
    ]);
    final seen = <String>{};
    return [
      for (final place in places)
        if (disk.folderExists(place.path) && seen.add(place.path)) place,
    ];
  }

  static List<String> _devices(
    FileSystemDatasource disk,
    HostPlatformEnum platform,
    String? user,
  ) {
    if (platform == HostPlatformEnum.windows) {
      return [for (var c = 65; c <= 90; c++) '${String.fromCharCode(c)}:\\'];
    }
    final mounts = platform == HostPlatformEnum.macos
        ? ['/Volumes']
        : [
            if (user != null) ...['/run/media/$user', '/media/$user'],
          ];
    return ['/', for (final mount in mounts) ..._foldersIn(disk, mount)];
  }

  static List<String> _foldersIn(FileSystemDatasource disk, String folder) {
    try {
      return [
        for (final found in disk.listFolder(folder))
          if (disk.stat(found)?.kind == FileKindEnum.folder) found,
      ];
    } on LocalFileException {
      return const [];
    }
  }
}
