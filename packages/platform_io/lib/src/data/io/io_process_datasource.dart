import 'dart:io';

import '../../domain/contracts/process_datasource.dart';
import '../../domain/entities/process_result_entity.dart';
import '../../domain/entities/started_process_entity.dart';
import '../../domain/exceptions/local_process_exception.dart';

class IoProcessDatasource implements ProcessDatasource {
  const IoProcessDatasource();

  @override
  Future<ProcessResultEntity> run(
    String command,
    List<String> arguments, {
    Map<String, String>? environment,
  }) async {
    try {
      final result = await Process.run(
        command,
        arguments,
        environment: environment,
      );

      return ProcessResultEntity(
        exitCode: result.exitCode,
        stdout: '${result.stdout}',
        stderr: '${result.stderr}',
      );
    } on ProcessException catch (e) {
      throw LocalProcessException(command, arguments, e.message, e.errorCode);
    }
  }

  @override
  Future<StartedProcessEntity> start(
    String command,
    List<String> arguments, {
    Map<String, String>? environment,
  }) async {
    try {
      final process = await Process.start(
        command,
        arguments,
        environment: environment,
      );

      return StartedProcessEntity(
        stdout: process.stdout,
        stderr: process.stderr,
        stdin: process.stdin,
        exitCode: process.exitCode,
        kill: process.kill,
      );
    } on ProcessException catch (e) {
      throw LocalProcessException(command, arguments, e.message, e.errorCode);
    }
  }
}
