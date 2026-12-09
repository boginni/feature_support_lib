# feature_file_picker

Native dialogs to pick a file, several files, a folder or a save location.

```dart
const FilePicker picker = FileSelectorFilePicker();

final file = await picker.pickFile(
  types: const [FileTypeGroupEntity(label: 'MIDI', extensions: ['mid', 'midi'])],
);
final folder = await picker.pickDirectory(initialDirectory: '/home/me');
```

- Depend on `FilePicker` and inject `FileSelectorFilePicker`, so tests can pass a fake.
- Labels are passed in by the app (no l10n here).
- Cancelling a dialog returns `null` (or an empty list).
- Linux needs no setup. macOS needs the `com.apple.security.files.user-selected.read-only` entitlement (`read-write` for save dialogs).
