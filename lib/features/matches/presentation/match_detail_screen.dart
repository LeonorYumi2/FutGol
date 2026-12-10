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
      reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? Duration.zero : const Duration(milliseconds: 170);
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (reduceMotion) return child;
    return FadeTransition(opacity: animation, child: child);
  }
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
    _match = widget.getMatchDetail(widget.id)..ignore();
  }

  void _retry(Future<FootballMatch> failed) {
    if (!identical(_match, failed)) return;
    final next = widget.getMatchDetail(widget.id)..ignore();
    setState(() {
      _match = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final request = _match;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: heritageSystemBars,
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
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: MatchLoading(),
                      )
                    else if (snapshot.hasError)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: MatchError(
                          snapshot.error,
                          onRetry: () => _retry(request),
                        ),
                      )
                    else ...[
                      SliverToBoxAdapter(
                        child: _ScorePanel(snapshot.requireData),
                      ),
                      SliverToBoxAdapter(
                        child: _MatchInformation(snapshot.requireData),
                      ),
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
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Space.sm, 0, Space.lg, Space.sm),
      child: Row(
        children: [
          const BackButton(color: forest),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Text('Detalle del partido', style: heading(19, forest)),
          ),
        ],
      ),
    ),
  );
}

class _ScorePanel extends StatelessWidget {
  const _ScorePanel(this.match);

  final FootballMatch match;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: forest,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                const Positioned.fill(child: StadiumPitch()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.lg,
                    Space.lg,
                    Space.lg,
                    Space.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(competitionName(match), style: heading(19, ivory)),
                      if (match.area case final area?) ...[
                        const SizedBox(height: Space.xs),
                        Text(
                          'Área · ${areaInSpanish(area)}',
                          style: const TextStyle(color: sage, fontSize: 12),
                        ),
                      ],
                      if (match.status != null) ...[
                        const SizedBox(height: Space.sm),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: MatchStatusLabel(match.status),
                        ),
                      ],
                      const SizedBox(height: Space.lg),
                      Matchup(match),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 16,
              child: CustomPaint(painter: TicketPerforation()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.xs,
                Space.lg,
                Space.md,
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded, size: 18, color: sage),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text(
                      localKickoff(match, includeDate: true),
                      style: const TextStyle(
                        color: ivory,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MatchInformation extends StatelessWidget {
  const _MatchInformation(this.match);

  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    final area = _Fact(
      icon: Icons.public_rounded,
      label: 'País o área',
      value: switch (match.area) {
        final String area => areaInSpanish(area),
        null => 'País o área no disponible',
      },
      background: mist,
    );
    final day = match.matchday;
    final habitual = match.venue == null ? match.homeVenue : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 15,
                child: Divider(color: brass, thickness: 2),
              ),
              const SizedBox(width: Space.sm),
              Flexible(
                child: Text('Ficha técnica', style: heading(20, forest)),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          if (day == null)
            area
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 3, child: area),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    flex: 2,
                    child: _Fact(
                      icon: Icons.flag_outlined,
                      label: 'Jornada',
                      value: '$day',
                      background: field,
                      numeric: true,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Space.sm),
          _Fact(
            icon: Icons.stadium_outlined,
            label: habitual == null ? 'Estadio' : 'Estadio habitual del local',
            value: match.venue ?? habitual ?? 'Estadio no disponible',
            note: habitual == null ? null : 'No confirmado para este encuentro',
            background: paper,
            horizontal: true,
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.label,
    required this.value,
    required this.background,
    this.numeric = false,
    this.horizontal = false,
    this.note,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color background;
  final bool numeric;
  final bool horizontal;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final symbol = Icon(icon, color: foliage, size: 20);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: Space.xs),
        Text(
          value,
          style: numeric ? scoreType(25, forest) : heading(14, forest),
        ),
        if (note case final text?) ...[
          const SizedBox(height: Space.xs),
          Text(text, style: const TextStyle(color: muted, fontSize: 12)),
        ],
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: background,
        border: Border.all(color: mist),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: horizontal
            ? Row(
                children: [
                  symbol,
                  const SizedBox(width: Space.md),
                  Expanded(child: copy),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  symbol,
                  const SizedBox(height: Space.sm),
                  copy,
                ],
              ),
      ),
    );
  }
}
