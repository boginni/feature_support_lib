import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakeFileSelector extends FileSelectorPlatform
    with MockPlatformInterfaceMixin {
  List<XTypeGroup>? typeGroups;
  String? initialDirectory;
  FileDialogOptions? directoryOptions;
  SaveDialogOptions? saveOptions;

  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    typeGroups = acceptedTypeGroups;
    this.initialDirectory = initialDirectory;
    return XFile('/songs/fur_elise.mid', name: 'fur_elise.mid');
  }

  @override
  Future<List<XFile>> openFiles({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async => [];

  @override
  Future<String?> getDirectoryPathWithOptions(FileDialogOptions options) async {
    directoryOptions = options;
    return '/home/me/projects';
  }

  @override
  Future<FileSaveLocation?> getSaveLocation({
    List<XTypeGroup>? acceptedTypeGroups,
    SaveDialogOptions options = const SaveDialogOptions(),
  }) async {
    saveOptions = options;
    return null;
  }
}

void main() {
  late _FakeFileSelector platform;
  const picker = FileSelectorFilePicker();

  setUp(() {
    platform = _FakeFileSelector();
    FileSelectorPlatform.instance = platform;
  });

  test(
    'given file types when picking a file then the dialog filters by them and the file comes back',
    () async {
      final file = await picker.pickFile(
        types: const [
          FileTypeGroupEntity(label: 'MIDI', extensions: ['mid', 'midi']),
        ],
        initialDirectory: '/songs',
      );

      expect(
        file,
        const PickedFileEntity(
          path: '/songs/fur_elise.mid',
          name: 'fur_elise.mid',
        ),
      );
      expect(platform.typeGroups?.single.label, 'MIDI');
      expect(platform.typeGroups?.single.extensions, ['mid', 'midi']);
      expect(platform.initialDirectory, '/songs');
    },
  );

  test(
    'given a start folder when picking a directory then the dialog opens there and allows new folders',
    () async {
      final directory = await picker.pickDirectory(initialDirectory: '/home');

      expect(directory, '/home/me/projects');
      expect(platform.directoryOptions?.initialDirectory, '/home');
      expect(platform.directoryOptions?.canCreateDirectories, isTrue);
    },
  );

  test(
    'given the dialog is cancelled when picking a save location then nothing comes back',
    () async {
      final path = await picker.pickSaveLocation(suggestedName: 'song.mid');

      expect(path, isNull);
      expect(platform.saveOptions?.suggestedName, 'song.mid');
    },
  );
}
