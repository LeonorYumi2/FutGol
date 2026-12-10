import 'football_match.dart';
import 'matches_repository.dart';

class GetMatchDetail {
  const GetMatchDetail(this._repository);

  final MatchesRepository _repository;

  Future<FootballMatch> call(int id) => _repository.getMatchDetail(id);
}
