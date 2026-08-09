import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker/talker.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

import '../logger/talker.dart';

part 'dio_client.g.dart';

Dio _createDioClient() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    TalkerDioLogger(
      talker: appTalker,
      settings: TalkerDioLoggerSettings(
        requestPen: AnsiPen()..green(),
        responsePen: AnsiPen()..cyan(),
        errorPen: AnsiPen()..red(),
      ),
    ),
  );

  return dio;
}

@riverpod
Dio dio(Ref ref) => _createDioClient();