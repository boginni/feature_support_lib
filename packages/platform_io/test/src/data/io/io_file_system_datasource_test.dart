import 'dart:io';

import 'package:platform_io/platform_io.dart';
import 'package:test/test.dart';

void main() {
  late Directory folder;
  final files = FileSystemDatasource.forThisPlatform();

  setUp(() => folder = Directory.systemTemp.createTempSync('platform_io'));
  tearDown(() => folder.deleteSync(recursive: true));

  test('given a file written when it is read then it says the same', () async {
    final path = files.join(folder.path, 'a.txt');

    await files.writeString(path, 'hello');

    expect(await files.readString(path), 'hello');
    expect(files.fileExists(path), isTrue);
    expect(files.stat(path)?.kind, FileKindEnum.file);
    expect(files.parentOf(path), folder.path);
  });

  test('given no file when it is read then a LocalFileException says so', () {
    expect(
      files.readBytes(files.join(folder.path, 'missing')),
      throwsA(isA<LocalFileException>()),
    );
  });

  test('given nothing at a path when it is statted then it is null', () {
    expect(files.stat(files.join(folder.path, 'missing')), isNull);
  });

  test(
    'given a folder made inside another when listed then it is there',
    () async {
      final inner = files.join(folder.path, 'a');

      await files.createFolder(files.join(inner, 'b'));

      expect(files.listFolder(inner), [files.join(inner, 'b')]);
      expect(files.stat(inner)?.kind, FileKindEnum.folder);
    },
  );

  test('given a command that is not there when started then it throws', () {
    expect(
      ProcessDatasource.forThisPlatform().start('no-such-command-here', []),
      throwsA(isA<LocalProcessException>()),
    );
  });

  test(
    'given work when run in the background then its value comes back',
    () async {
      expect(
        await BackgroundWorkDatasource.forThisPlatform().run(() => 6 * 7),
        42,
      );
    },
  );
}
