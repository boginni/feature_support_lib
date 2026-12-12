import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/file_entry_entity.dart';
import '../../domain/entities/file_picker_mode_enum.dart';
import '../components/file_entries_component.dart';
import '../components/file_list_message_component.dart';
import '../components/file_new_folder_component.dart';
import '../components/file_picker_footer_component.dart';
import '../components/file_picker_toolbar_component.dart';
import '../components/file_places_component.dart';
import '../controllers/file_browser_controller.dart';
import '../controllers/file_browser_store.dart';
import '../controllers/file_browser_store_state.dart';
import '../entities/file_picker_texts_entity.dart';

class FileBrowserView extends StatefulWidget {
  const FileBrowserView({
    super.key,
    required this.controller,
    required this.texts,
    required this.onPicked,
    required this.onCancel,
  });

  final FileBrowserController controller;
  final FilePickerTextsEntity texts;
  final ValueChanged<List<String>> onPicked;
  final VoidCallback onCancel;

  @override
  State<FileBrowserView> createState() => _FileBrowserViewState();
}

class _FileBrowserViewState extends State<FileBrowserView> {
  FileBrowserController get controller => widget.controller;

  FileBrowserStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(controller.init());
      }
    });
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Future<void> _finish(Future<List<String>?> picking) async {
    final picked = await picking;
    if (mounted && picked != null) {
      widget.onPicked(picked);
    }
  }

  void _confirm() => unawaited(_finish(controller.confirm()));

  void _select(FileEntryEntity entry) {
    final keyboard = HardwareKeyboard.instance;
    controller.select(
      entry,
      add: keyboard.isControlPressed || keyboard.isMetaPressed,
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final by = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };
    if (by == 0) {
      return KeyEventResult.ignored;
    }
    if (by < 0 && HardwareKeyboard.instance.isAltPressed) {
      unawaited(controller.up());
      return KeyEventResult.handled;
    }
    controller.move(by);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showSelected());
    return KeyEventResult.handled;
  }

  void _showSelected() {
    final selected = mounted ? store.selected.lastOrNull : null;
    if (selected == null) {
      return;
    }
    final key = FileEntriesComponent.keyOf(selected) as GlobalObjectKey;
    if (key.currentContext case final row?) {
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        unawaited(Scrollable.ensureVisible(row, alignmentPolicy: policy));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;
    final request = store.request;
    final mode = request.mode;
    final saving = mode == FilePickerModeEnum.save;
    return Focus(
      canRequestFocus: false,
      onKeyEvent: _onKey,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, child) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 190,
              child: FilePlacesComponent(
                places: store.places,
                folder: store.folder,
                texts: texts,
                onOpen: controller.open,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilePickerToolbarComponent(
                    folder: store.folder,
                    search: store.search,
                    searchFocused: !saving,
                    hidden: store.hidden,
                    texts: texts,
                    onUp: controller.up,
                    onOpen: controller.open,
                    onSearch: controller.filter,
                    onSubmitted: _confirm,
                    onToggleHidden: controller.toggleHidden,
                    onNewFolder: saving || mode == FilePickerModeEnum.folder
                        ? () => controller.nameFolder(on: true)
                        : null,
                  ),
                  if (store.namingFolder)
                    FileNewFolderComponent(
                      name: store.folderName,
                      failed: store.folderFailure != null,
                      texts: texts,
                      onCreate: controller.createFolder,
                      onCancel: () => controller.nameFolder(on: false),
                    ),
                  const Divider(height: 1),
                  Expanded(
                    child: switch (store.state) {
                      FileBrowserStoreInitialState() => const SizedBox.shrink(),
                      FileBrowserStoreLoadingState() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      FileBrowserStoreFailureState(:final error) =>
                        FileListMessageComponent(
                          icon: Icons.error_outline,
                          text: texts.couldNotOpenFolder,
                          detail: '$error',
                          action: TextButton(
                            onPressed: () => controller.open(store.folder),
                            child: Text(texts.retry),
                          ),
                        ),
                      FileBrowserStoreEmptyState() => FileListMessageComponent(
                        icon: Icons.folder_open_outlined,
                        text: texts.empty,
                      ),
                      FileBrowserStoreSuccessState(:final shown) =>
                        FileEntriesComponent(
                          entries: shown,
                          isSelected: store.isSelected,
                          plugins: controller.plugins,
                          scroll: store.scroll,
                          several: mode == FilePickerModeEnum.files,
                          onSelect: _select,
                          onToggle: (entry) =>
                              controller.select(entry, add: true),
                          onActivate: (entry) =>
                              unawaited(_finish(controller.activate(entry))),
                        ),
                    },
                  ),
                  const Divider(height: 1),
                  FilePickerFooterComponent(
                    types: request.types,
                    type: store.type,
                    replacing: store.replacing,
                    fileName: saving ? store.fileName : null,
                    confirmLabel:
                        request.confirmLabel ??
                        switch (mode) {
                          FilePickerModeEnum.file ||
                          FilePickerModeEnum.files => texts.open,
                          FilePickerModeEnum.folder => texts.selectFolder,
                          FilePickerModeEnum.save => texts.save,
                        },
                    canConfirm: () => controller.canConfirm,
                    texts: texts,
                    onType: controller.setType,
                    onNameChanged: controller.renamed,
                    onCancel: widget.onCancel,
                    onConfirm: _confirm,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
