## 0.1.0

- `HostPlatformDatasource`, `FileSystemDatasource`, `ProcessDatasource` and
  `BackgroundWorkDatasource`, each with `forThisPlatform()`: `dart:io` and
  `dart:isolate` on native, the browser on the web, nothing elsewhere.
- `LocalFileException` and `LocalProcessException` in place of `dart:io`'s
  `FileSystemException` and `ProcessException`.
