import '../domain/football_match.dart';

class MatchModel {
  static const _matchdayStages = {
    'REGULAR_SEASON',
    'GROUP_STAGE',
    'LEAGUE_STAGE',
    'LEAGUE_PHASE',
    'APERTURA',
    'CLAUSURA',
    'CHAMPIONSHIP_ROUND',
    'RELEGATION_ROUND',
  };

  static FootballMatch parse(Object? value) {
    if (value is! Map<String, dynamic> || value['id'] is! int) {
      throw const FormatException('match.id');
    }
    final score = _object(_object(value['score'])['fullTime']);
    final competition = _object(value['competition']);
    final rawDate = _text(value['utcDate']);
    final utcDate = rawDate == null
        ? null
        : DateTime.tryParse(rawDate)?.toUtc();
    final day = value['matchday'];
    final stage = _text(value['stage']);
    final hasMatchday = stage == null || _matchdayStages.contains(stage);

    return FootballMatch(
      id: value['id'] as int,
      home: _team(value['homeTeam']),
      away: _team(value['awayTeam']),
      utcDate: utcDate,
      competition: _text(competition['name']),
      competitionId: competition['id'] is int ? competition['id'] as int : null,
      competitionEmblem: _text(competition['emblem']),
      area:
          _text(_object(value['area'])['name']) ??
          _text(_object(competition['area'])['name']),
      status: _text(value['status']),
      matchday: hasMatchday && day is int && day > 0 ? day : null,
      venue: _text(value['venue']),
      homeGoals: _goals(score['home']),
      awayGoals: _goals(score['away']),
    );
  }

  static Map<String, dynamic> _object(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static int? _goals(Object? value) =>
      value is int && value >= 0 ? value : null;

  static Team _team(Object? value) {
    final team = _object(value);
    return Team(
      id: team['id'] is int ? team['id'] as int : null,
      name: _text(team['name']) ?? _text(team['shortName']),
      crest: _text(team['crest']),
    );
  }
}
