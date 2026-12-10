import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futgol/features/matches/domain/football_match.dart';
import 'package:futgol/features/matches/domain/get_match_detail.dart';
import 'package:futgol/features/matches/domain/get_matches_by_date.dart';
import 'package:futgol/features/matches/domain/match_failure.dart';
import 'package:futgol/features/matches/domain/matches_repository.dart';
import 'package:futgol/main.dart';

const match = FootballMatch(
  id: 42,
  home: Team(name: 'Equipo Azul'),
  away: Team(name: 'Equipo Verde'),
  competition: 'Liga de prueba',
  status: 'TIMED',
);

class FakeRepository implements MatchesRepository {
  final dates = <DateTime>[];
  final ids = <int>[];
  final initial = Completer<List<FootballMatch>>();
  final detail = Completer<FootballMatch>();

  @override
  Future<List<FootballMatch>> getMatchesByDate(DateTime date) {
    dates.add(date);
    return dates.length == 1 ? initial.future : Future.value([]);
  }

  @override
  Future<FootballMatch> getMatchDetail(int id) {
    ids.add(id);
    return detail.future;
  }
}

Future<FakeRepository> mountApp(WidgetTester tester) async {
  final repository = FakeRepository();
  await tester.pumpWidget(
    FutGolApp(
      getMatchesByDate: GetMatchesByDate(repository),
      getMatchDetail: GetMatchDetail(repository),
    ),
  );
  return repository;
}

void main() {
  testWidgets('consulta hoy y muestra carga y error en español', (
    tester,
  ) async {
    final repo = await mountApp(tester);
    final now = DateTime.now();
    expect(repo.dates.single, DateTime(now.year, now.month, now.day));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repo.initial.completeError(MatchFailure.connection);
    await tester.pumpAndSettle();
    expect(find.text(MatchFailure.connection.message), findsOneWidget);
  });

  testWidgets(
    'calendario conserva la consulta al cancelar o elegir el mismo día',
    (tester) async {
      final repo = await mountApp(tester);
      repo.initial.complete([match]);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();
      final picker = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      final today = repo.dates.single;
      expect(picker.initialDate, today);
      expect(
        picker.firstDate,
        DateTime(today.year, today.month, today.day - 30),
      );
      expect(
        picker.lastDate,
        DateTime(today.year, today.month, today.day + 30),
      );
      await tester.tap(find.text('Cancelar', findRichText: true));
      await tester.pumpAndSettle();
      expect(repo.dates, hasLength(1));
      expect(find.text('Equipo Azul'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();
      final labels = MaterialLocalizations.of(
        tester.element(find.byType(DatePickerDialog)),
      );
      await tester.tap(find.text(labels.okButtonLabel));
      await tester.pumpAndSettle();
      expect(repo.dates, hasLength(1));

      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();
      final day = today.day == 1 ? 2 : today.day - 1;
      await tester.tap(find.text('$day'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels.okButtonLabel));
      await tester.pumpAndSettle();
      expect(repo.dates.last, DateTime(today.year, today.month, day));
      expect(repo.dates, hasLength(2));
      expect(
        find.text('No hay partidos programados en esta fecha'),
        findsOneWidget,
      );
    },
  );

  testWidgets('detalle solicita el ID y volver conserva la lista', (
    tester,
  ) async {
    final repo = await mountApp(tester);
    repo.initial.complete([match]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Equipo Azul'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(repo.ids, [42]);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repo.detail.complete(
      const FootballMatch(
        id: 42,
        home: Team(name: 'Equipo Azul'),
        away: Team(name: 'Equipo Verde'),
        competition: 'Liga de prueba',
        area: 'Ecuador',
        status: 'FINISHED',
        homeGoals: 0,
        awayGoals: 1,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 – 1'), findsOneWidget);
    expect(find.text('Ecuador'), findsOneWidget);
    expect(find.text('Estadio no disponible'), findsOneWidget);
    expect(find.text('Finalizado'), findsOneWidget);
    expect(find.text('Jornada'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Equipo Azul'), findsOneWidget);
    expect(find.text('vs'), findsOneWidget);
    expect(repo.dates, hasLength(1));
  });

  testWidgets('muestra un error específico de detalle', (tester) async {
    final repo = await mountApp(tester);
    repo.initial.complete([match]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Equipo Azul'));
    await tester.pump();
    repo.detail.completeError(MatchFailure.notFound);
    await tester.pumpAndSettle();
    expect(find.text(MatchFailure.notFound.message), findsOneWidget);
  });
}
