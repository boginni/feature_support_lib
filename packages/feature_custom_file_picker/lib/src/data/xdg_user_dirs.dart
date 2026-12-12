import '../domain/entities/file_place_kind_enum.dart';

// Linux names the user's folders in their language, in user-dirs.dirs.
abstract final class XdgUserDirs {
  static const _kinds = {
    'DESKTOP': FilePlaceKindEnum.desktop,
    'DOCUMENTS': FilePlaceKindEnum.documents,
    'DOWNLOAD': FilePlaceKindEnum.downloads,
    'MUSIC': FilePlaceKindEnum.music,
    'PICTURES': FilePlaceKindEnum.pictures,
    'VIDEOS': FilePlaceKindEnum.videos,
  };

  static final _line = RegExp(
    r'^\s*XDG_(\w+)_DIR\s*=\s*"(.*)"',
    multiLine: true,
  );

  static Map<FilePlaceKindEnum, String> parse(
    String text, {
    required String home,
  }) => {
    for (final match in _line.allMatches(text))
      ?_kinds[match[1]]: match[2]!.replaceFirst(r'$HOME', home),
  };
}
