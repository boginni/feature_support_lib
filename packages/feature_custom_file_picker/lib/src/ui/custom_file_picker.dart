import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../data/local_file_browser_source.dart';
import '../domain/contracts/file_browser_source.dart';
import '../domain/entities/file_picker_mode_enum.dart';
import '../domain/entities/file_picker_request_entity.dart';
import 'controllers/file_browser_controller.dart';
import 'controllers/file_browser_store.dart';
import 'entities/file_picker_texts_entity.dart';
import 'plugins/file_picker_plugin.dart';
import 'views/file_browser_view.dart';

// Keep one for the whole app: it remembers the folder last picked from.
class CustomFilePicker implements FilePicker {
  CustomFilePicker({
    required this.navigatorKey,
    required this.texts,
    this.plugins = const [],
    this.source = const LocalFileBrowserSource(),
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final FilePickerTextsEntity Function(BuildContext context) texts;
  final List<FilePickerPlugin> plugins;
  final FileBrowserSource source;

  String? _lastFolder;

  @override
  Future<PickedFileEntity?> pickFile({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? confirmLabel,
  }) async => (await _pickFiles(
    FilePickerModeEnum.file,
    types,
    initialDirectory,
    confirmLabel,
  )).firstOrNull;

  @override
  Future<List<PickedFileEntity>> pickFiles({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? confirmLabel,
  }) => _pickFiles(
    FilePickerModeEnum.files,
    types,
    initialDirectory,
    confirmLabel,
  );

  @override
  Future<String?> pickDirectory({
    String? initialDirectory,
    String? confirmLabel,
  }) async => (await _show(
    FilePickerRequestEntity(
      mode: FilePickerModeEnum.folder,
      initialFolder: initialDirectory ?? _lastFolder,
      confirmLabel: confirmLabel,
    ),
  )).firstOrNull;

  @override
  Future<String?> pickSaveLocation({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? suggestedName,
    String? confirmLabel,
  }) async => (await _show(
    FilePickerRequestEntity(
      mode: FilePickerModeEnum.save,
      types: types,
      initialFolder: initialDirectory ?? _lastFolder,
      suggestedName: suggestedName,
      confirmLabel: confirmLabel,
    ),
  )).firstOrNull;

  Future<List<PickedFileEntity>> _pickFiles(
    FilePickerModeEnum mode,
    List<FileTypeGroupEntity> types,
    String? initialDirectory,
    String? confirmLabel,
  ) async => [
    for (final path in await _show(
      FilePickerRequestEntity(
        mode: mode,
        types: types,
        initialFolder: initialDirectory ?? _lastFolder,
        confirmLabel: confirmLabel,
      ),
    ))
      PickedFileEntity(path: path, name: p.basename(path)),
  ];

  Future<List<String>> _show(FilePickerRequestEntity request) async {
    final context = navigatorKey.currentContext;
    if (context == null) {
      throw StateError('The navigator of CustomFilePicker is not on screen');
    }
    final controller = FileBrowserController(
      store: FileBrowserStore(request),
      source: source,
      plugins: plugins,
    );
    final picked = await showDialog<List<String>>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960, maxHeight: 640),
          child: FileBrowserView(
            controller: controller,
            texts: texts(context),
            onPicked: Navigator.of(context).pop,
            onCancel: Navigator.of(context).pop,
          ),
        ),
      ),
    );
    controller.close();
    if (picked == null || picked.isEmpty) {
      return const [];
    }
    _lastFolder = p.dirname(picked.first);
    return picked;
  }
}
