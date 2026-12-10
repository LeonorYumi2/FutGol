import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/api_client.dart';
import 'core/app_theme.dart';
import 'features/matches/data/matches_remote_data_source.dart';
import 'features/matches/data/matches_repository_impl.dart';
import 'features/matches/domain/get_match_detail.dart';
import 'features/matches/domain/get_matches_by_date.dart';
import 'features/matches/presentation/home_screen.dart';

void main() {
  const token = String.fromEnvironment('FOOTBALL_API_KEY');
  final repository = MatchesRepositoryImpl(
    MatchesRemoteDataSource(createFootballClient(token), token: token),
  );
  runApp(
    FutGolApp(
      getMatchesByDate: GetMatchesByDate(repository),
      getMatchDetail: GetMatchDetail(repository),
    ),
  );
}

class FutGolApp extends StatelessWidget {
  const FutGolApp({
    super.key,
    required this.getMatchesByDate,
    required this.getMatchDetail,
  });

  final GetMatchesByDate getMatchesByDate;
  final GetMatchDetail getMatchDetail;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FutGOL',
    debugShowCheckedModeBanner: false,
    theme: futGolTheme,
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: HomeScreen(
      getMatchesByDate: getMatchesByDate,
      getMatchDetail: getMatchDetail,
    ),
  );
}
