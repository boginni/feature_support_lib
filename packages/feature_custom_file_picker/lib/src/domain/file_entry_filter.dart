import 'package:feature_file_picker/feature_file_picker.dart';

import 'entities/file_entry_entity.dart';

abstract final class FileEntryFilter {
  static List<FileEntryEntity> apply(
    List<FileEntryEntity> entries, {
    FileTypeGroupEntity? type,
    String search = '',
    bool hidden = false,
    bool foldersOnly = false,
  }) {
    final wanted = search.trim().toLowerCase();
    final extensions = {
      for (final e in type?.extensions ?? const <String>[]) e.toLowerCase(),
    };
    return [
      for (final entry in entries)
        if ((hidden || !entry.isHidden) &&
            (entry.isFolder || !foldersOnly) &&
            (entry.isFolder ||
                extensions.isEmpty ||
                extensions.contains(entry.extension)) &&
            entry.name.toLowerCase().contains(wanted))
          entry,
    ]..sort(_compare);
  }

  static int _compare(FileEntryEntity a, FileEntryEntity b) {
    if (a.isFolder != b.isFolder) {
      return a.isFolder ? -1 : 1;
    }
    final byName = _natural(a.name.toLowerCase(), b.name.toLowerCase());
    return byName != 0 ? byName : a.name.compareTo(b.name);
  }

  static final _parts = RegExp(r'\d+|\D+');

  // "Song 2" before "Song 10".
  static int _natural(String a, String b) {
    final x = _parts.allMatches(a).map((m) => m[0]!).toList();
    final y = _parts.allMatches(b).map((m) => m[0]!).toList();
    for (var i = 0; i < x.length && i < y.length; i++) {
      final m = BigInt.tryParse(x[i]);
      final n = BigInt.tryParse(y[i]);
      final order = m != null && n != null
          ? m.compareTo(n)
          : x[i].compareTo(y[i]);
      if (order != 0) {
        return order;
      }
    }
    return x.length.compareTo(y.length);
  }
}
