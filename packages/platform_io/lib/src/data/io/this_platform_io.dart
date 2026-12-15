import '../../domain/contracts/background_work_datasource.dart';
import '../../domain/contracts/file_system_datasource.dart';
import '../../domain/contracts/host_platform_datasource.dart';
import '../../domain/contracts/process_datasource.dart';
import 'io_background_work_datasource.dart';
import 'io_file_system_datasource.dart';
import 'io_host_platform_datasource.dart';
import 'io_process_datasource.dart';

HostPlatformDatasource hostPlatform() => const IoHostPlatformDatasource();

FileSystemDatasource fileSystem() => const IoFileSystemDatasource();

ProcessDatasource processes() => const IoProcessDatasource();

BackgroundWorkDatasource backgroundWork() => const IoBackgroundWorkDatasource();
