# feature_custom_file_picker

A file picker drawn by the app instead of the system, so its rows can show more: an
icon for a Flutter project, a play button under a song.

It implements `feature_file_picker`'s `FilePicker`, and depends on it for that, so an
app switches by injecting this one instead:

```dart
// One for the whole app: it remembers the folder last picked from.
final FilePicker picker = CustomFilePicker(
  navigatorKey: appRoutes.navigatorKey,
  texts: (context) => filePickerTexts(context.l10n),
  plugins: [MediaFilePickerPlugin(...)],
);
```

## Plugins

Extend `FilePickerPlugin`; the picker knows nothing about what a plugin is for.

| Method | For |
| --- | --- |
| `folderShown(entries)` | Reading what takes time, once per folder. The rows are drawn again when it completes. |
| `icon(context, entry)` | The row's icon, files and folders. The first plugin with one wins. |
| `preview(context, entry)` | What shows under the row. Every plugin's is shown. |
| `closed()` | Letting go of what the previews hold. |

## Its parts, in a page

The components are exported, so a page of the app can be built from them without
picking anything. `resource_monitor` shows what fills the disk this way:
`FilePlacesComponent(names: ...)`, `FilePathComponent` and
`FileEntriesComponent(sizeLabel: ...)`, with a plugin whose preview is a bar.

## Using it

- Click selects, double click or Enter opens; arrows move, Alt+Up goes to the parent.
  Picking several files, Ctrl or Cmd click (or the checkboxes) adds to the selection.
- Saving over a file asks first. Saving and picking a folder can create folders.
- Labels are passed in by the app (no l10n here).
- Desktop only: it reads the disk with `dart:io`. A sandboxed macOS app may only read
  what the system's own dialog returned: keep `FileSelectorFilePicker` there.
