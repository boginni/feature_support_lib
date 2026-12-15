import '../../domain/contracts/background_work_datasource.dart';
import '../../domain/contracts/file_system_datasource.dart';
import '../../domain/contracts/host_platform_datasource.dart';
import '../../domain/contracts/process_datasource.dart';
import '../../domain/entities/host_platform_enum.dart';
import '../unsupported/fixed_host_platform_datasource.dart';
import '../unsupported/inline_background_work_datasource.dart';
import '../unsupported/unsupported_process_datasource.dart';
import 'web_file_system_datasource.dart';

HostPlatformDatasource hostPlatform() =>
    const FixedHostPlatformDatasource(HostPlatformEnum.web);

FileSystemDatasource fileSystem() => WebFileSystemDatasource(readPaths: {});

ProcessDatasource processes() => const UnsupportedProcessDatasource();

BackgroundWorkDatasource backgroundWork() =>
    const InlineBackgroundWorkDatasource();
