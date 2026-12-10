class Team {
  const Team({this.name, this.crest});

  final String? name;
  final String? crest;
}

class FootballMatch {
  const FootballMatch({
    required this.id,
    required this.home,
    required this.away,
    this.utcDate,
    this.competition,
    this.competitionId,
    this.competitionEmblem,
    this.area,
    this.status,
    this.matchday,
    this.venue,
    this.homeGoals,
    this.awayGoals,
  });

  final int id;
  final Team home;
  final Team away;
  final DateTime? utcDate;
  final String? competition;
  final int? competitionId;
  final String? competitionEmblem;
  final String? area;
  final String? status;
  final int? matchday;
  final String? venue;
  final int? homeGoals;
  final int? awayGoals;
}
