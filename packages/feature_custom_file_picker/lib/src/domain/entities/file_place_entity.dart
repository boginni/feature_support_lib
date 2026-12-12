import 'file_place_kind_enum.dart';

class FilePlaceEntity {
  const FilePlaceEntity({required this.path, required this.kind});

  final String path;
  final FilePlaceKindEnum kind;

  @override
  bool operator ==(Object other) =>
      other is FilePlaceEntity && other.path == path && other.kind == kind;

  @override
  int get hashCode => Object.hash(path, kind);
}
