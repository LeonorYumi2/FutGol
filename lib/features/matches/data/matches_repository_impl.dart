import '../../../core/local_day.dart';
import '../domain/football_match.dart';
import '../domain/match_failure.dart';
import '../domain/matches_repository.dart';
import 'matches_remote_data_source.dart';

class MatchesRepositoryImpl implements MatchesRepository {
  MatchesRepositoryImpl(this._remote);

  final MatchesRemoteDataSource _remote;
  final _teamVenues = <int, Future<String?>>{};

  @override
  Future<List<FootballMatch>> getMatchesByDate(DateTime date) async {
    final day = LocalDay(date);
    final matches = await _remote.fetchMatches(day);
    return matches.where((match) {
      final kickoff = match.utcDate;
      return kickoff != null && day.contains(kickoff);
    }).toList()..sort((a, b) => a.utcDate!.compareTo(b.utcDate!));
  }

  @override
  Future<FootballMatch> getMatchDetail(int id) async {
    final match = await _remote.fetchDetail(id);
    final teamId = match.home.id;
    if (match.venue != null || teamId == null || teamId <= 0) return match;

    final lookup = _teamVenues.putIfAbsent(
      teamId,
      () => _remote.fetchTeamVenue(teamId),
    );
    try {
      final homeVenue = await lookup;
      return homeVenue == null ? match : match.withHomeVenue(homeVenue);
    } on MatchFailure {
      if (identical(_teamVenues[teamId], lookup)) _teamVenues.remove(teamId);
      return match;
    }
  }
}
