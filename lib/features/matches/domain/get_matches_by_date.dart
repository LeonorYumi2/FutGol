import 'football_match.dart';
import 'matches_repository.dart';

class GetMatchesByDate {
  const GetMatchesByDate(this._repository);

  final MatchesRepository _repository;

  Future<List<FootballMatch>> call(DateTime date) =>
      _repository.getMatchesByDate(date);
}
