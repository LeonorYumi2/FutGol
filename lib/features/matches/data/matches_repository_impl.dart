import '../../../core/local_day.dart';
import '../domain/football_match.dart';
import '../domain/matches_repository.dart';
import 'matches_remote_data_source.dart';

class MatchesRepositoryImpl implements MatchesRepository {
  const MatchesRepositoryImpl(this._remote);

  final MatchesRemoteDataSource _remote;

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
  Future<FootballMatch> getMatchDetail(int id) => _remote.fetchDetail(id);
}
