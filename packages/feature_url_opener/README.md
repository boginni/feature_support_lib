# feature_url_opener

Opens a link outside the app: the browser for web pages, the mail app for `mailto:`, and so on.

```dart
const UrlOpener urlOpener = UrlLauncherUrlOpener();

final hasOpened = await urlOpener.open(Uri.parse('https://example.com/terms'));
```

- Depend on `UrlOpener` and inject `UrlLauncherUrlOpener`, so tests can pass a fake.
- `open` gives `false` when nothing on the device can open the link.
- Works on Android, iOS, Linux, macOS, web and Windows. Android 11+ apps that open links other than `http(s)` list them under `<queries>` in `AndroidManifest.xml`; iOS lists the schemes in `LSApplicationQueriesSchemes`.
