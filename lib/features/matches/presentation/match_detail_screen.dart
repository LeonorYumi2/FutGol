import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_theme.dart';
import '../domain/football_match.dart';
import '../domain/get_match_detail.dart';
import 'match_widgets.dart';
import 'stadium_art.dart';

class MatchDetailRoute extends MaterialPageRoute<void> {
  MatchDetailRoute({required super.builder, required this.reduceMotion});

  final bool reduceMotion;

  @override
  Duration get transitionDuration =>
      reduceMotion ? Duration.zero : const Duration(milliseconds: 260);

  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? Duration.zero : const Duration(milliseconds: 220);
}

class MatchDetailScreen extends StatefulWidget {
  const MatchDetailScreen({
    super.key,
    required this.id,
    required this.getMatchDetail,
  });

  final int id;
  final GetMatchDetail getMatchDetail;

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  late Future<FootballMatch> _match;

  @override
  void initState() {
    super.initState();
    _match = widget.getMatchDetail(widget.id);
  }

  void _retry(Future<FootballMatch> failed) {
    if (!identical(_match, failed)) return;
    setState(() => _match = widget.getMatchDetail(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    final request = _match;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: stadiumSystemBars,
      child: Scaffold(
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: FutureBuilder<FootballMatch>(
              future: request,
              builder: (context, snapshot) => CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: _DetailHeader()),
                  if (snapshot.connectionState != ConnectionState.done)
                    const SliverFillRemaining(hasScrollBody: false, child: MatchLoading())
                  else if (snapshot.hasError)
                    SliverFillRemaining(hasScrollBody: false,
                      child: MatchError(snapshot.error, onRetry: () => _retry(request)))
                  else ...[
                    SliverToBoxAdapter(child: _ScorePanel(snapshot.requireData)),
                    SliverToBoxAdapter(child: _MatchInformation(snapshot.requireData)),
                  ],
                  const SliverToBoxAdapter(child: DataCredit()),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: stadium,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.lg, Space.sm),
        child: Row(children: [
          const BackButton(color: chalk),
          const SizedBox(width: Space.sm),
          Expanded(child: Text('Detalle del partido', style: displayType(30, chalk))),
        ]),
      ),
    ),
  );
}

class _ScorePanel extends StatelessWidget {
  const _ScorePanel(this.match);

  final FootballMatch match;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: stadium,
    child: Stack(children: [
      const Positioned.fill(child: StadiumPitch()),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 32),
        child: Column(children: [
          Text(competitionName(match), textAlign: TextAlign.center, style: displayType(29, chalk)),
          if (match.status != null) ...[
            const SizedBox(height: Space.sm),
            MatchStatusLabel(match.status),
          ],
          const SizedBox(height: Space.xl),
          Matchup(match, featured: true),
        ]),
      ),
    ]),
  );
}

class _MatchInformation extends StatelessWidget {
  const _MatchInformation(this.match);

  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    final rows = [
      _InfoRow(Icons.emoji_events_outlined, 'Competición', competitionName(match)),
      _InfoRow(Icons.public_rounded, 'País o área', match.area ?? 'País o área no disponible'),
      if (match.matchday case final day?) _InfoRow(Icons.format_list_numbered_rounded, 'Jornada', '$day'),
      _InfoRow(Icons.stadium_outlined, 'Estadio', match.venue ?? 'Estadio no disponible'),
      _InfoRow(Icons.schedule_rounded, 'Fecha y hora local', localKickoff(match, includeDate: true)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Información del encuentro', style: displayType(32, stadium)),
          const SizedBox(height: Space.md),
          DecoratedBox(
            decoration: BoxDecoration(
              color: paper, border: Border.all(color: mist),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: Column(children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: mist),
                  rows[i],
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.sm),
    child: Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: mist, borderRadius: BorderRadius.circular(6)),
          child: Padding(padding: const EdgeInsets.all(Space.sm),
            child: Icon(icon, size: 20, color: grass)),
        ),
        const SizedBox(width: Space.md),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: muted, fontSize: 12)),
            Text(value, style: const TextStyle(color: stadium, fontWeight: FontWeight.w700)),
          ],
        )),
      ],
    ),
  );
}
