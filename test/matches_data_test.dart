import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futgol/core/api_client.dart';
import 'package:futgol/core/local_day.dart';
import 'package:futgol/features/matches/data/match_model.dart';
import 'package:futgol/features/matches/data/matches_remote_data_source.dart';
import 'package:futgol/features/matches/data/matches_repository_impl.dart';
import 'package:futgol/features/matches/domain/match_failure.dart';

Map<String, Object?> fixture(int id, DateTime instant) => {
  'id': id,
  'utcDate': instant.toIso8601String(),
};

void main() {
  late Dio dio;
  late MatchesRepositoryImpl repository;

  setUp(() {
    dio = createFootballClient('test-token');
    repository = MatchesRepositoryImpl(
      MatchesRemoteDataSource(dio, token: 'test-token'),
    );
  });

  tearDown(() => dio.close(force: true));

  test('pide las fechas UTC necesarias, filtra los límites y ordena', () async {
    final date = DateTime(2026, 3, 8);
    final day = LocalDay(date);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.uri.path, '/v4/matches');
          expect(options.headers['X-Auth-Token'], 'test-token');
          final from = DateTime.parse(
            '${options.queryParameters['dateFrom']}T00:00:00Z',
          );
          final to = DateTime.parse(
            '${options.queryParameters['dateTo']}T00:00:00Z',
          );
          expect(
            day.utcStart.difference(from).inHours,
            inInclusiveRange(0, 23),
          );
          expect(day.utcEnd.isAfter(to), isFalse);
          expect(to.difference(day.utcEnd).inHours, inInclusiveRange(0, 23));
          handler.resolve(
            Response<Object?>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'matches': [
                  fixture(1, day.utcStart.subtract(const Duration(seconds: 1))),
                  fixture(3, day.utcEnd.subtract(const Duration(seconds: 1))),
                  fixture(2, day.utcStart),
                  fixture(4, day.utcEnd),
                ],
              },
            ),
          );
        },
      ),
    );
    final matches = await repository.getMatchesByDate(date);
    expect(matches.map((match) => match.id), [2, 3]);
  });

  test('consulta detalle por ID y conserva valores opcionales', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.uri.path, '/v4/matches/42');
          handler.resolve(
            Response<Object?>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'id': 42,
                'area': {'name': 'Ecuador'},
                'matchday': 9,
                'stage': 'GROUP_STAGE',
                'score': {
                  'fullTime': {'home': 0, 'away': null},
                },
              },
            ),
          );
        },
      ),
    );
    final match = await repository.getMatchDetail(42);
    expect(match.area, 'Ecuador');
    expect(match.matchday, 9);
    expect(match.homeGoals, 0);
    expect(match.awayGoals, isNull);
    expect(match.venue, isNull);
    expect(
      MatchModel.parse({'id': 42, 'matchday': 9, 'stage': 'FINAL'}).matchday,
      isNull,
    );
  });

  for (final entry in {
    401: MatchFailure.authentication,
    403: MatchFailure.authentication,
    404: MatchFailure.notFound,
    429: MatchFailure.rateLimited,
    503: MatchFailure.server,
  }.entries) {
    test('clasifica HTTP ${entry.key}', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException.badResponse(
                statusCode: entry.key,
                requestOptions: options,
                response: Response<Object?>(
                  requestOptions: options,
                  statusCode: entry.key,
                ),
              ),
            );
          },
        ),
      );
      await expectLater(repository.getMatchDetail(42), throwsA(entry.value));
    });
  }

  for (final entry in {
    DioExceptionType.connectionError: MatchFailure.connection,
    DioExceptionType.receiveTimeout: MatchFailure.timeout,
  }.entries) {
    test('clasifica ${entry.key.name}', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(requestOptions: options, type: entry.key),
            );
          },
        ),
      );
      await expectLater(repository.getMatchDetail(42), throwsA(entry.value));
    });
  }

  test('rechaza una respuesta sin la lista de partidos', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response<Object?>(
              requestOptions: options,
              statusCode: 200,
              data: {},
            ),
          );
        },
      ),
    );
    await expectLater(
      repository.getMatchesByDate(DateTime.now()),
      throwsA(MatchFailure.invalidResponse),
    );
  });

  test('detecta que falta un token antes de enviar la solicitud', () async {
    final remote = MatchesRemoteDataSource(dio, token: '');
    await expectLater(
      remote.fetchDetail(42),
      throwsA(MatchFailure.missingToken),
    );
  });
  test(
    'registra tipo y código HTTP sin exponer token ni detalles de respuesta',
    () async {
      final messages = <String>[];
      final remote = MatchesRemoteDataSource(
        dio,
        token: 'test-token',
        writeLog: messages.add,
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException.badResponse(
                statusCode: 403,
                requestOptions: options,
                response: Response<Object?>(
                  requestOptions: options,
                  statusCode: 403,
                  data: {'message': 'test-token'},
                ),
              ),
            );
          },
        ),
      );
      await expectLater(
        remote.fetchDetail(42),
        throwsA(MatchFailure.authentication),
      );
      expect(messages, ['badResponse (HTTP 403)']);
    },
  );

  test(
    'rechaza un detalle con identificador distinto y registra su código',
    () async {
      final messages = <String>[];
      final remote = MatchesRemoteDataSource(
        dio,
        token: 'test-token',
        writeLog: messages.add,
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<Object?>(
                requestOptions: options,
                statusCode: 200,
                data: {'id': 99},
              ),
            );
          },
        ),
      );
      await expectLater(
        remote.fetchDetail(42),
        throwsA(MatchFailure.invalidResponse),
      );
      expect(messages, ['invalidResponse (HTTP 200)']);
    },
  );

  test('mapea el identificador y el emblema real de una competición', () {
    final match = MatchModel.parse({
      'id': 330299,
      'competition': {
        'id': 2015,
        'name': 'Ligue 1',
        'emblem': 'https://crests.football-data.org/FL1.png',
      },
    });
    expect(match.competitionId, 2015);
    expect(match.competitionEmblem, 'https://crests.football-data.org/FL1.png');
  });
}
