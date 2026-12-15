import 'file_kind_enum.dart';

class FileStatEntity {
  const FileStatEntity({
    required this.kind,
    required this.size,
    required this.modified,
  });

  final FileKindEnum kind;
  final int size;
  final DateTime modified;
}
