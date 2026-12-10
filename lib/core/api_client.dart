import 'package:dio/dio.dart';

Dio createFootballClient(String token) => Dio(
  BaseOptions(
    baseUrl: 'https://api.football-data.org/v4/',
    headers: {'X-Auth-Token': token},
    connectTimeout: const Duration(seconds: 12),
    sendTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 15),
    followRedirects: false,
  ),
);
