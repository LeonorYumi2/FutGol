import 'football_match.dart';

abstract interface class MatchesRepository {
  Future<List<FootballMatch>> getMatchesByDate(DateTime date);
  Future<FootballMatch> getMatchDetail(int id);
}
