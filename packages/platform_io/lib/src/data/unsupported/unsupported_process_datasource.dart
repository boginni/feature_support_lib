import '../../domain/contracts/process_datasource.dart';
import '../../domain/entities/process_result_entity.dart';
import '../../domain/entities/started_process_entity.dart';
import '../../domain/exceptions/local_process_exception.dart';

class UnsupportedProcessDatasource implements ProcessDatasource {
  const UnsupportedProcessDatasource();

  @override
  Future<ProcessResultEntity> run(
    String command,
    List<String> arguments, {
    Map<String, String>? environment,
  }) async => throw LocalProcessException(
    command,
    arguments,
    'Processes are not available on this platform',
    0,
  );

  @override
  Future<StartedProcessEntity> start(
    String command,
    List<String> arguments, {
    Map<String, String>? environment,
  }) async => throw LocalProcessException(
    command,
    arguments,
    'Processes are not available on this platform',
    0,
  );
}
