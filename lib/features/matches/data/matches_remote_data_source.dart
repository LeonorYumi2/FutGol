import 'dart:developer' as developer;
import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/local_day.dart';
import '../domain/football_match.dart';
import '../domain/match_failure.dart';
import 'match_model.dart';

class MatchesRemoteDataSource {
  MatchesRemoteDataSource(
    this._dio, {
    required String token,
    void Function(String message) writeLog = _writeDeveloperLog,
  }) : _hasToken = token.trim().isNotEmpty,
       _writeLog = writeLog;

  final Dio _dio;
  final bool _hasToken;
  final void Function(String message) _writeLog;

  Future<List<FootballMatch>> fetchMatches(LocalDay day) {
    final end = day.utcEnd;
    final endDate = DateTime.utc(end.year, end.month, end.day);
    final exclusiveDate = end == endDate
        ? endDate
        : DateTime.utc(end.year, end.month, end.day + 1);
    return _get(
      'matches',
      query: {
        'dateFrom': day.utcStart.toIso8601String().split('T').first,
        'dateTo': exclusiveDate.toIso8601String().split('T').first,
      },
      parse: (json) {
        if (json is! Map<String, dynamic> || json['matches'] is! List) {
          throw const FormatException('matches');
        }
        final matches = (json['matches'] as List)
            .map(MatchModel.parse)
            .toList();
        if (matches.isNotEmpty &&
            matches.every((match) => match.utcDate == null)) {
          throw const FormatException('matches.utcDate');
        }
        if (matches.any((match) => match.utcDate == null)) {
          _log('invalidMatchDate', 200);
        }
        return matches;
      },
    );
  }

  Future<FootballMatch> fetchDetail(int id) => _get(
    'matches/$id',
    parse: (json) {
      final match = MatchModel.parse(json);
      if (match.id != id) throw const FormatException('match.id');
      return match;
    },
  );

  Future<T> _get<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Object?) parse,
  }) async {
    if (!_hasToken) {
      _log('missingToken');
      throw MatchFailure.missingToken;
    }
    int? status;
    try {
      final response = await _dio.get<Object?>(path, queryParameters: query);
      status = response.statusCode;
      return parse(response.data);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      _log(error.type.name, code);
      throw switch (code) {
        401 || 403 => MatchFailure.authentication,
        404 => MatchFailure.notFound,
        429 => MatchFailure.rateLimited,
        _ => switch (error.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout => MatchFailure.timeout,
          DioExceptionType.connectionError ||
          DioExceptionType.badCertificate => MatchFailure.connection,
          DioExceptionType.badResponse => MatchFailure.server,
          _ when error.error is SocketException => MatchFailure.connection,
          _ => MatchFailure.invalidResponse,
        },
      };
    } on FormatException {
      _log('invalidResponse', status);
      throw MatchFailure.invalidResponse;
    }
  }

  void _log(String type, [int? status]) {
    _writeLog(status == null ? type : '$type (HTTP $status)');
  }
}

void _writeDeveloperLog(String message) {
  developer.log(message, name: 'FutGOL.api', level: 900);
}
