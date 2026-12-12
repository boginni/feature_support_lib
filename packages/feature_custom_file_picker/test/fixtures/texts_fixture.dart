import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';

final textsFixture = FilePickerTextsEntity(
  places: const {
    FilePlaceKindEnum.home: 'Home',
    FilePlaceKindEnum.music: 'Music',
  },
  open: 'Open',
  save: 'Save',
  selectFolder: 'Select folder',
  cancel: 'Cancel',
  search: 'Search',
  up: 'Up',
  hiddenFiles: 'Hidden files',
  newFolder: 'New folder',
  folderName: 'Folder name',
  create: 'Create',
  couldNotCreateFolder: 'Could not create it',
  fileName: 'File name',
  replace: 'Replace',
  alreadyExists: (name) => '$name already exists',
  empty: 'Nothing here',
  couldNotOpenFolder: 'Could not open this folder',
  retry: 'Try again',
);
