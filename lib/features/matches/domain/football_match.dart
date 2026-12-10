class Team {
  const Team({this.id, this.name, this.crest});

  final int? id;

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
    this.homeVenue,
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
  final String? homeVenue;
  final int? homeGoals;
  final int? awayGoals;

  FootballMatch withHomeVenue(String value) => FootballMatch(
    id: id,
    home: home,
    away: away,
    utcDate: utcDate,
    competition: competition,
    competitionId: competitionId,
    competitionEmblem: competitionEmblem,
    area: area,
    status: status,
    matchday: matchday,
    venue: venue,
    homeVenue: value,
    homeGoals: homeGoals,
    awayGoals: awayGoals,
  );
}
