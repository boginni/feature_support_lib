import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FileEntryEntity entry(String name, {bool folder = false}) =>
      FileEntryEntity(path: '/$name', name: name, isFolder: folder);

  final entries = [
    entry('Song 10.MID'),
    entry('song 2.mid'),
    entry('notes.txt'),
    entry('.hidden.mid'),
    entry('Zoo', folder: true),
    entry('albums', folder: true),
  ];

  List<String> names(Iterable<FileEntryEntity> entries) => [
    for (final e in entries) e.name,
  ];

  test(
    'given a type of file '
    'when the entries are filtered '
    'then folders come first, numbers in order, and hidden ones stay out',
    () {
      expect(
        names(
          FileEntryFilter.apply(
            entries,
            type: const FileTypeGroupEntity(
              label: 'MIDI',
              extensions: ['mid'],
            ),
          ),
        ),
        ['albums', 'Zoo', 'song 2.mid', 'Song 10.MID'],
      );
    },
  );

  test(
    'given a search '
    'when the entries are filtered '
    'then only names holding it are left',
    () {
      expect(names(FileEntryFilter.apply(entries, search: ' SONG ')), [
        'song 2.mid',
        'Song 10.MID',
      ]);
    },
  );

  test('given only folders are wanted then files are left out', () {
    expect(names(FileEntryFilter.apply(entries, foldersOnly: true)), [
      'albums',
      'Zoo',
    ]);
  });
}
