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
  FakeRepository(this.following);
  final List<FootballMatch> following;
  MatchFailure? followingError;
  final dates = <DateTime>[];
  final ids = <int>[];
  final initial = Completer<List<FootballMatch>>();
  final detail = Completer<FootballMatch>();

  @override
  Future<List<FootballMatch>> getMatchesByDate(DateTime date) {
    dates.add(date);
    if (dates.length == 1) return initial.future;
    if (followingError case final error?) return Future.error(error);
    return Future.value(following);
  }

  @override
  Future<FootballMatch> getMatchDetail(int id) {
    ids.add(id);
    return detail.future;
  }
}

Future<FakeRepository> mountApp(
  WidgetTester tester, {
  List<FootballMatch> following = const [],
}) async {
  final repository = FakeRepository(following);
  await tester.pumpWidget(
    FutGolApp(
      getMatchesByDate: GetMatchesByDate(repository),
      getMatchDetail: GetMatchDetail(repository),
    ),
  );
  return repository;
}

void main() {
  testWidgets('el detalle etiqueta el estadio habitual y traduce el área', (
    tester,
  ) async {
    final repo = await mountApp(tester);
    repo.initial.complete([match]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Equipo Azul'));
    await tester.pump();
    repo.detail.complete(
      const FootballMatch(
        id: 42,
        home: Team(name: 'Equipo Azul'),
        away: Team(name: 'Equipo Verde'),
        area: 'France',
        homeVenue: 'Estadio del club',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Francia'), findsOneWidget);
    expect(find.text('Estadio habitual del local'), findsOneWidget);
    expect(find.text('No confirmado para este encuentro'), findsOneWidget);
    expect(find.text('Estadio del club'), findsOneWidget);
    expect(find.text('Estadio no disponible'), findsNothing);
  });

  testWidgets('el calendario acepta días límite y rechaza los exteriores', (
    tester,
  ) async {
    final repo = await mountApp(tester);
    repo.initial.complete([]);
    await tester.pumpAndSettle();
    final today = repo.dates.single;
    Future<void> submit(DateTime invalid, DateTime valid) async {
      await tester.tap(find.text('Cambiar fecha'));
      await tester.pumpAndSettle();
      final labels = MaterialLocalizations.of(
        tester.element(find.byType(DatePickerDialog)),
      );
      await tester.tap(find.byTooltip(labels.inputDateModeButtonLabel));
      await tester.pumpAndSettle();
      final calls = repo.dates.length;
      final field = find.byType(TextFormField);
      await tester.enterText(field, labels.formatCompactDate(invalid));
      await tester.tap(find.text(labels.okButtonLabel));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(repo.dates, hasLength(calls));
      await tester.enterText(field, labels.formatCompactDate(valid));
      await tester.tap(find.text(labels.okButtonLabel));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsNothing);
      expect(repo.dates, hasLength(calls + 1));
      expect(repo.dates.last, valid);
    }

    DateTime relative(int days) =>
        DateTime(today.year, today.month, today.day + days);
    await submit(relative(-31), relative(-30));
    await submit(relative(31), relative(30));
  });

  testWidgets('un error inmediato al cambiar fecha llega a la pantalla', (
    tester,
  ) async {
    final repo = await mountApp(tester);
    repo.initial.complete([]);
    repo.followingError = MatchFailure.connection;
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cambiar fecha'));
    await tester.pumpAndSettle();
    final picker = find.byType(DatePickerDialog);
    final today = repo.dates.single;
    final day = today.day == 1 ? 2 : today.day - 1;
    final labels = MaterialLocalizations.of(tester.element(picker));
    await tester.tap(find.descendant(of: picker, matching: find.text('$day')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(labels.okButtonLabel));
    await tester.pumpAndSettle();
    expect(repo.dates, hasLength(2));
    expect(find.text(MatchFailure.connection.message), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('diseño compacto con texto ampliado y movimiento reducido', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 690);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final repo = await mountApp(tester);
    const featured = FootballMatch(
      id: 8,
      home: Team(name: 'Club Deportivo Internacional'),
      away: Team(name: 'Asociación Deportiva Metropolitana'),
      competition: 'Campeonato Nacional',
      status: 'FINISHED',
      homeGoals: 10,
      awayGoals: 11,
    );
    repo.initial.complete([featured]);
    await tester.pumpAndSettle();
    final home = find.text('Club Deportivo Internacional');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(home.hitTestable());
    await tester.pump();
    expect(repo.ids, [8]);
    repo.detail.complete(featured);
    await tester.pumpAndSettle();
    expect(find.text('Detalle del partido'), findsOneWidget);
    expect(find.text('10 – 11'), findsOneWidget);
    expect(find.text('Asociación Deportiva Metropolitana'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'cambia la fecha y conserva los resultados al volver del detalle',
    (tester) async {
      final utc = DateTime(2026, 2, 14, 23, 5).toUtc();
      final selectedMatch = FootballMatch(
        id: 77,
        home: const Team(name: 'Equipo de la fecha elegida'),
        away: const Team(name: 'Visitante'),
        utcDate: utc,
      );
      final repo = await mountApp(tester, following: [selectedMatch]);
      repo.initial.complete([]);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cambiar fecha'));
      await tester.pumpAndSettle();
      final today = repo.dates.single;
      final day = today.day == 1 ? 2 : today.day - 1;
      final dialog = find.byType(DatePickerDialog);
      final labels = MaterialLocalizations.of(tester.element(dialog));
      await tester.tap(
        find.descendant(of: dialog, matching: find.text('$day')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels.okButtonLabel));
      await tester.pumpAndSettle();
      expect(find.text('Partidos del día'), findsOneWidget);
      expect(find.text('1 encuentro'), findsOneWidget);
      expect(find.text('23:05'), findsOneWidget);
      await tester.tap(find.text('Equipo de la fecha elegida'));
      await tester.pump();
      repo.detail.complete(selectedMatch);
      await tester.pumpAndSettle();
      expect(find.text('País o área no disponible'), findsOneWidget);
      expect(find.textContaining('14 de febrero de 2026'), findsOneWidget);
      expect(find.textContaining('23:05'), findsOneWidget);
      expect(find.text('Jornada'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(repo.ids, [77]);
      expect(repo.dates, [today, DateTime(today.year, today.month, day)]);
      expect(find.text('Equipo de la fecha elegida'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();
      expect(
        tester.widget<DatePickerDialog>(dialog).initialDate,
        repo.dates.last,
      );
    },
  );

  testWidgets('reintentar solicita una vez y conserva la fecha', (
    tester,
  ) async {
    final repo = await mountApp(tester);
    repo.initial.completeError(MatchFailure.connection);
    await tester.pumpAndSettle();
    expect(repo.dates, hasLength(1));
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(repo.dates, [repo.dates.first, repo.dates.first]);
    expect(find.text('Sin encuentros'), findsOneWidget);
  });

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
