import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futgol/core/api_client.dart';
import 'package:futgol/core/local_day.dart';
import 'package:futgol/features/matches/data/matches_remote_data_source.dart';
import 'package:futgol/features/matches/data/matches_repository_impl.dart';
import 'package:futgol/features/matches/domain/match_failure.dart';

void main() {
  late Dio dio;
  late MatchesRepositoryImpl repo;
  late List<String> paths;

  setUp(() {
    dio = createFootballClient('test-token');
    repo = MatchesRepositoryImpl(
      MatchesRemoteDataSource(dio, token: 'test-token'),
    );
    paths = [];
  });
  tearDown(() => dio.close(force: true));

  Map<String, Object?> match({int id = 42, String? venue, DateTime? utc}) => {
    'id': id,
    'venue': venue,
    'utcDate': utc?.toIso8601String(),
    'homeTeam': {'id': 8, 'name': 'Local completo'},
    'awayTeam': {'id': 9, 'name': 'Visitante completo'},
    'score': {
      'fullTime': {'home': 0, 'away': 1},
    },
  };

  void intercept(
    FutureOr<Map<String, Object?>> Function(RequestOptions) respond,
  ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          paths.add(options.uri.path);
          try {
            final body = await respond(options);
            handler.resolve(
              Response<Object?>(
                requestOptions: options,
                statusCode: 200,
                data: body,
              ),
            );
          } on DioException catch (error) {
            handler.reject(error);
          }
        },
      ),
    );
  }

  test(
    'el estadio específico tiene prioridad y evita consultar el equipo',
    () async {
      intercept((_) => match(venue: ' Estadio específico '));
      final result = await repo.getMatchDetail(42);
      expect(result.venue, 'Estadio específico');
      expect(result.homeVenue, isNull);
      expect(paths, ['/v4/matches/42']);
    },
  );

  test(
    'usa el estadio del equipo como dato separado y conserva el marcador',
    () async {
      intercept(
        (request) => request.uri.path.endsWith('/teams/8')
            ? {'id': 8, 'venue': ' Estadio habitual '}
            : match(),
      );
      final result = await repo.getMatchDetail(42);
      expect(result.venue, isNull);
      expect(result.homeVenue, 'Estadio habitual');
      expect(result.homeGoals, 0);
      expect(result.awayGoals, 1);
      expect(result.id, 42);
      expect(paths, ['/v4/matches/42', '/v4/teams/8']);
    },
  );

  test(
    '564783 usa el estadio habitual del equipo 285 con venue vacío',
    () async {
      intercept(
        (request) => switch (request.uri.path) {
          '/v4/matches/564783' => {
            'id': 564783,
            'venue': '',
            'homeTeam': {'id': 285},
          },
          '/v4/teams/285' => {
            'id': 285,
            'venue': 'Estadio Manuel Martínez Valero',
          },
          _ => throw StateError('Ruta inesperada: ${request.uri.path}'),
        },
      );

      final detail = await repo.getMatchDetail(564783);
      expect(detail.id, 564783);
      expect(detail.venue, isNull);
      expect(detail.homeVenue, 'Estadio Manuel Martínez Valero');
      expect(paths, ['/v4/matches/564783', '/v4/teams/285']);
    },
  );

  test('la ausencia válida del estadio también se conserva en caché', () async {
    intercept(
      (request) => request.uri.path.endsWith('/teams/8')
          ? {'id': 8, 'venue': null}
          : match(),
    );
    expect((await repo.getMatchDetail(42)).homeVenue, isNull);
    expect((await repo.getMatchDetail(42)).homeVenue, isNull);
    expect(paths.where((p) => p == '/v4/teams/8'), hasLength(1));
  });

  test(
    'un fallo del equipo conserva el detalle y permite consultar de nuevo',
    () async {
      intercept((request) {
        if (!request.uri.path.endsWith('/teams/8')) return match();
        if (paths.where((p) => p == '/v4/teams/8').length == 1) {
          throw DioException(
            requestOptions: request,
            type: DioExceptionType.connectionError,
          );
        }
        return {'id': 8, 'venue': 'Estadio recuperado'};
      });
      expect((await repo.getMatchDetail(42)).homeVenue, isNull);
      expect((await repo.getMatchDetail(42)).homeVenue, 'Estadio recuperado');
    },
  );

  test(
    'la caché comparte una petición de equipo entre detalles simultáneos',
    () async {
      final team = Completer<Map<String, Object?>>();
      final started = Completer<void>();
      intercept((request) {
        if (request.uri.path.endsWith('/teams/8')) {
          if (!started.isCompleted) started.complete();
          return team.future;
        }
        return match(id: int.parse(request.uri.pathSegments.last));
      });
      final first = repo.getMatchDetail(42);
      final second = repo.getMatchDetail(43);
      await started.future;
      team.complete({'id': 8, 'venue': 'Estadio habitual'});
      expect((await first).homeVenue, 'Estadio habitual');
      expect((await second).homeVenue, 'Estadio habitual');
      expect((await repo.getMatchDetail(43)).homeVenue, 'Estadio habitual');
      expect(paths.where((p) => p == '/v4/teams/8'), hasLength(1));
    },
  );

  test('Home y detalle mantienen ID, instante, equipos y marcador', () async {
    final date = DateTime(2026, 12, 10);
    final last = LocalDay(date).utcEnd.subtract(const Duration(seconds: 1));
    intercept((request) {
      if (request.uri.path == '/v4/matches') {
        expect(
          request.queryParameters.keys,
          unorderedEquals(['dateFrom', 'dateTo']),
        );
        return {
          'matches': [
            match(utc: last),
            match(id: 43, utc: LocalDay(date).utcEnd),
          ],
        };
      }
      return match(utc: last, venue: 'Estadio específico');
    });
    final card = (await repo.getMatchesByDate(date)).single;
    final detail = await repo.getMatchDetail(card.id);
    expect(
      DateTime(
        detail.utcDate!.toLocal().year,
        detail.utcDate!.toLocal().month,
        detail.utcDate!.toLocal().day,
      ),
      date,
    );
    expect(
      (
        detail.id,
        detail.utcDate,
        detail.home.name,
        detail.away.name,
        detail.homeGoals,
        detail.awayGoals,
      ),
      (
        card.id,
        card.utcDate,
        card.home.name,
        card.away.name,
        card.homeGoals,
        card.awayGoals,
      ),
    );
    expect(paths, ['/v4/matches', '/v4/matches/42']);
  });

  test(
    'el límite local cuenta el estadio y no envía la petición undécima',
    () async {
      final day = DateTime(2026, 12, 10);
      intercept(
        (request) => switch (request.uri.path) {
          '/v4/matches' => {'matches': []},
          '/v4/teams/8' => {'id': 8, 'venue': 'Estadio habitual'},
          _ => match(),
        },
      );
      for (var i = 0; i < 8; i++) {
        expect(await repo.getMatchesByDate(day), isEmpty);
      }
      expect((await repo.getMatchDetail(42)).homeVenue, 'Estadio habitual');
      await expectLater(
        repo.getMatchesByDate(day),
        throwsA(MatchFailure.rateLimited),
      );
      expect(paths, hasLength(10));
    },
  );

  test(
    'HTTP 429 del equipo mantiene el detalle y evita otra llamada inmediata',
    () async {
      intercept((request) {
        if (!request.uri.path.endsWith('/teams/8')) return match();
        throw DioException.badResponse(
          statusCode: 429,
          requestOptions: request,
          response: Response<Object?>(requestOptions: request, statusCode: 429),
        );
      });
      expect((await repo.getMatchDetail(42)).homeVenue, isNull);
      await expectLater(
        repo.getMatchDetail(43),
        throwsA(MatchFailure.rateLimited),
      );
      expect(paths, ['/v4/matches/42', '/v4/teams/8']);
    },
  );
}
