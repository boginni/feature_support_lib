import 'dart:async';

import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:path/path.dart' as p;

import '../../domain/contracts/file_browser_source.dart';
import '../../domain/entities/file_entry_entity.dart';
import '../../domain/entities/file_picker_mode_enum.dart';
import '../../domain/entities/file_place_kind_enum.dart';
import '../../domain/file_entry_filter.dart';
import '../plugins/file_picker_plugin.dart';
import 'file_browser_store.dart';
import 'file_browser_store_state.dart';

class FileBrowserController {
  const FileBrowserController({
    required this.store,
    required this.source,
    this.plugins = const [],
  });

  final FileBrowserStore store;
  final FileBrowserSource source;
  final List<FilePickerPlugin> plugins;

  FilePickerModeEnum get _mode => store.request.mode;

  Future<void> init() async {
    final request = store.request;
    store.fileName.text = request.suggestedName ?? '';
    store.update(
      state: const FileBrowserStoreState.loading(),
      type: request.types.firstOrNull,
    );
    final places = await source.places();
    if (store.closed) {
      return;
    }
    store.update(places: places);
    final wanted = request.initialFolder;
    final home =
        places.where((s) => s.kind == FilePlaceKindEnum.home).firstOrNull ??
        places.firstOrNull;
    final there = wanted != null && await source.folderExists(wanted);
    if (!store.closed) {
      await open(there ? wanted : home?.path ?? p.rootPrefix(p.current));
    }
  }

  Future<void> open(String folder) async {
    store.search.clear();
    store.update(
      folder: folder,
      selected: const [],
      state: const FileBrowserStoreState.loading(),
      namingFolder: false,
      folderFailure: () => null,
      replacing: () => null,
    );
    final List<FileEntryEntity> entries;
    try {
      entries = await source.list(folder);
    } catch (e) {
      if (!store.closed && store.folder == folder) {
        store.update(state: FileBrowserStoreState.failure(e));
      }
      return;
    }
    if (store.closed || store.folder != folder) {
      return;
    }
    _show(entries);
    if (store.scroll.hasClients) {
      store.scroll.jumpTo(0);
    }
    await Future.wait([for (final p in plugins) p.folderShown(entries)]);
    if (!store.closed && store.folder == folder) {
      store.update();
    }
  }

  Future<void> up() async {
    final parent = p.dirname(store.folder);
    if (parent != store.folder) {
      await open(parent);
    }
  }

  void filter() => _refilter();

  void setType(FileTypeGroupEntity type) {
    store.update(type: type);
    _refilter();
  }

  void toggleHidden() {
    store.update(hidden: !store.hidden);
    _refilter();
  }

  void select(FileEntryEntity entry, {bool add = false}) {
    if (_mode == FilePickerModeEnum.save && !entry.isFolder) {
      store.fileName.text = entry.name;
    }
    final adding = add && _mode == FilePickerModeEnum.files && !entry.isFolder;
    store.update(
      replacing: () => null,
      selected: !adding
          ? [entry]
          : store.isSelected(entry)
          ? [
              for (final s in store.selected)
                if (s.path != entry.path) s,
            ]
          : [
              for (final s in store.selected)
                if (!s.isFolder) s,
              entry,
            ],
    );
  }

  void move(int by) {
    final state = store.state;
    if (state is! FileBrowserStoreSuccessState) {
      return;
    }
    final shown = state.shown;
    final last = store.selected.lastOrNull;
    final at = last == null
        ? -1
        : shown.indexWhere((entry) => entry.path == last.path);
    final next = at < 0
        ? (by > 0 ? 0 : shown.length - 1)
        : (at + by).clamp(0, shown.length - 1);
    select(shown[next]);
  }

  // A double click or Enter: the paths picked, or null to stay open.
  Future<List<String>?> activate(FileEntryEntity entry) async {
    if (entry.isFolder) {
      await open(entry.path);
      return null;
    }
    select(entry);
    return confirm();
  }

  Future<List<String>?> confirm() async {
    final selected = store.selected;
    switch (_mode) {
      case FilePickerModeEnum.folder:
        return [selected.firstOrNull?.path ?? store.folder];
      case FilePickerModeEnum.file || FilePickerModeEnum.files:
        if (selected.isEmpty) {
          return null;
        }
        if (selected.first.isFolder) {
          await open(selected.first.path);
          return null;
        }
        return [for (final s in selected) s.path];
      case FilePickerModeEnum.save:
        return _save();
    }
  }

  bool get canConfirm => switch (_mode) {
    FilePickerModeEnum.folder => store.folder.isNotEmpty,
    FilePickerModeEnum.file ||
    FilePickerModeEnum.files => store.selected.isNotEmpty,
    FilePickerModeEnum.save => store.fileName.text.trim().isNotEmpty,
  };

  void renamed() => store.update(replacing: () => null);

  void nameFolder({required bool on}) {
    store.folderName.clear();
    store.update(namingFolder: on, folderFailure: () => null);
  }

  Future<void> createFolder() async {
    final name = store.folderName.text.trim();
    if (name.isEmpty) {
      return;
    }
    final String created;
    try {
      created = await source.createFolder(store.folder, name);
    } catch (e) {
      if (!store.closed) {
        store.update(folderFailure: () => e);
      }
      return;
    }
    if (!store.closed) {
      await open(created);
    }
  }

  void close() {
    for (final plugin in plugins) {
      plugin.closed();
    }
  }

  Future<List<String>?> _save() async {
    final name = store.fileName.text.trim();
    if (name.isEmpty) {
      return null;
    }
    final path = p.normalize(p.join(store.folder, name));
    if (await source.folderExists(path)) {
      if (!store.closed) {
        store.fileName.clear();
        await open(path);
      }
      return null;
    }
    if (store.replacing != path && await source.exists(path)) {
      if (!store.closed) {
        store.update(replacing: () => path);
      }
      return null;
    }
    return [path];
  }

  void _refilter() {
    if (store.state case FileBrowserStoreListedState(:final entries)) {
      _show(entries);
    }
  }

  void _show(List<FileEntryEntity> entries) {
    final shown = FileEntryFilter.apply(
      entries,
      type: store.type,
      search: store.search.text,
      hidden: store.hidden,
      foldersOnly: _mode == FilePickerModeEnum.folder,
    );
    final paths = {for (final entry in shown) entry.path};
    store.update(
      selected: [
        for (final s in store.selected)
          if (paths.contains(s.path)) s,
      ],
      state: shown.isEmpty
          ? FileBrowserStoreState.empty(entries: entries)
          : FileBrowserStoreState.success(entries: entries, shown: shown),
    );
  }
}
