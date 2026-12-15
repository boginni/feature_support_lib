# platform_io

The one place `dart:io` and `dart:isolate` are imported. Everything else asks
these interfaces, so it builds and runs on every platform, the web included:

| Interface | Native (`dart:io`) | Web | Elsewhere |
| --- | --- | --- | --- |
| `HostPlatformDatasource` | the OS, environment, path separator, home | `HostPlatformEnum.web`, no environment | `HostPlatformEnum.other` |
| `FileSystemDatasource` | files and folders | reads URLs (`blob:` from a file picker, `http(s):`), writes nothing | throws `LocalFileException` |
| `ProcessDatasource` | `Process.run`, `Process.start` | throws `LocalProcessException` | throws `LocalProcessException` |
| `BackgroundWorkDatasource` | `Isolate.run` | runs on the event loop | runs on the event loop |

```dart
final files = FileSystemDatasource.forThisPlatform();
final bytes = await files.readBytes(path);
```

Each `forThisPlatform()` is picked by a conditional import
(`dart.library.io`, `dart.library.js_interop`), never by checking the platform
at run time. Inject the interfaces, so tests can give fakes.

Failures are this package's own exceptions, so callers never import `dart:io`
to catch them: `LocalFileException` (with the path) and `LocalProcessException`
(command, arguments, message, exit code).
