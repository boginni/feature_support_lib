import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../domain/contracts/file_browser_source.dart';
import '../domain/entities/file_entry_entity.dart';
import '../domain/entities/file_place_entity.dart';
import '../domain/entities/file_place_kind_enum.dart';
import 'xdg_user_dirs.dart';

class LocalFileBrowserSource implements FileBrowserSource {
  const LocalFileBrowserSource();

  @override
  Future<List<FilePlaceEntity>> places() => Isolate.run(_places);

  @override
  Future<List<FileEntryEntity>> list(String folder) =>
      Isolate.run(() => _list(folder));

  @override
  Future<bool> folderExists(String path) async => Directory(path).existsSync();

  @override
  Future<bool> exists(String path) async =>
      FileSystemEntity.typeSync(path) != FileSystemEntityType.notFound;

  @override
  Future<String> createFolder(String parent, String name) async {
    final path = p.join(parent, name);
    if (await exists(path)) {
      throw FileSystemException('Already exists', path);
    }
    return (await Directory(path).create()).path;
  }

  static List<FileEntryEntity> _list(String folder) {
    final entries = <FileEntryEntity>[];
    for (final found in Directory(folder).listSync()) {
      final stat = found.statSync();
      // A link to nothing.
      if (stat.type == FileSystemEntityType.notFound) {
        continue;
      }
      entries.add(
        FileEntryEntity(
          path: found.path,
          name: p.basename(found.path),
          isFolder: stat.type == FileSystemEntityType.directory,
          size: stat.size,
          modified: stat.modified,
        ),
      );
    }
    return entries;
  }

  static List<FilePlaceEntity> _places() {
    final environment = Platform.environment;
    final home = environment['HOME'] ?? environment['USERPROFILE'];
    final places = <FilePlaceEntity>[];
    if (home != null) {
      final config = File(
        p.join(
          environment['XDG_CONFIG_HOME'] ?? p.join(home, '.config'),
          'user-dirs.dirs',
        ),
      );
      final named = config.existsSync()
          ? XdgUserDirs.parse(config.readAsStringSync(), home: home)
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
                p.join(home, Platform.isMacOS ? 'Movies' : 'Videos'),
            kind: FilePlaceKindEnum.videos,
          ),
        ]);
    }
    places.addAll([
      for (final path in _devices(environment['USER']))
        FilePlaceEntity(path: path, kind: FilePlaceKindEnum.device),
    ]);
    final seen = <String>{};
    return [
      for (final place in places)
        if (Directory(place.path).existsSync() && seen.add(place.path)) place,
    ];
  }

  static List<String> _devices(String? user) {
    if (Platform.isWindows) {
      return [for (var c = 65; c <= 90; c++) '${String.fromCharCode(c)}:\\'];
    }
    final mounts = Platform.isMacOS
        ? ['/Volumes']
        : [
            if (user != null) ...['/run/media/$user', '/media/$user'],
          ];
    return ['/', for (final mount in mounts) ..._foldersIn(mount)];
  }

  static List<String> _foldersIn(String folder) {
    try {
      return [
        for (final found in Directory(folder).listSync())
          if (found is Directory) found.path,
      ];
    } on FileSystemException {
      return const [];
    }
  }
}
