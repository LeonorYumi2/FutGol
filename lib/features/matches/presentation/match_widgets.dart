import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../core/app_theme.dart';
import '../domain/football_match.dart';
import '../domain/match_failure.dart';
import 'stadium_art.dart';

String? matchStatus(String? status) => switch (status) {
  'SCHEDULED' => 'Programado',
  'TIMED' => 'Confirmado',
  'LIVE' || 'IN_PLAY' => 'En juego',
  'PAUSED' => 'En pausa',
  'FINISHED' => 'Finalizado',
  'SUSPENDED' => 'Suspendido',
  'POSTPONED' => 'Aplazado',
  'CANCELLED' => 'Cancelado',
  'AWARDED' => 'Resultado adjudicado',
  null => null,
  _ => status,
};

const _areasInSpanish = {
  'africa': 'África',
  'asia': 'Asia',
  'austria': 'Austria',
  'belgium': 'Bélgica',
  'brazil': 'Brasil',
  'czech republic': 'República Checa',
  'czechia': 'Chequia',
  'denmark': 'Dinamarca',
  'england': 'Inglaterra',
  'france': 'Francia',
  'germany': 'Alemania',
  'greece': 'Grecia',
  'ireland': 'Irlanda',
  'italy': 'Italia',
  'mexico': 'México',
  'netherlands': 'Países Bajos',
  'northern ireland': 'Irlanda del Norte',
  'norway': 'Noruega',
  'poland': 'Polonia',
  'scotland': 'Escocia',
  'south america': 'Sudamérica',
  'spain': 'España',
  'sweden': 'Suecia',
  'switzerland': 'Suiza',
  'turkey': 'Turquía',
  'türkiye': 'Turquía',
  'united kingdom': 'Reino Unido',
  'united states': 'Estados Unidos',
  'united states of america': 'Estados Unidos',
  'wales': 'Gales',
  'world': 'Mundo',
};

String areaInSpanish(String area) =>
    _areasInSpanish[area.toLowerCase()] ?? area;

String competitionName(FootballMatch match) =>
    match.competition ?? 'Competición no disponible';

String localKickoff(FootballMatch match, {bool includeDate = false}) {
  final kickoff = match.utcDate?.toLocal();
  if (kickoff == null) return 'Horario no disponible';
  return (includeDate ? DateFormat.yMMMMd('es').add_Hm() : DateFormat.Hm('es'))
      .format(kickoff);
}

class MatchStatusLabel extends StatelessWidget {
  const MatchStatusLabel(this.status, {super.key});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final title = matchStatus(status);
    if (title == null) return const SizedBox.shrink();
    final (background, ink) = switch (status) {
      'LIVE' || 'IN_PLAY' => (sage, forest),
      'FINISHED' || 'AWARDED' => (const Color(0xFFD7E6DB), forest),
      'POSTPONED' ||
      'PAUSED' ||
      'SUSPENDED' => (const Color(0xFFF3E5CB), const Color(0xFF634306)),
      'CANCELLED' => (const Color(0xFFF3DDDA), const Color(0xFF802E29)),
      _ => (mist, forest),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: ink,
          fontSize: 12,
          height: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match, required this.onTap});

  final FootballMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (home, away) = _goals(match);
    return Material(
      color: paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: const BorderSide(color: mist),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked =
                  constraints.maxWidth < 255 ||
                  MediaQuery.textScalerOf(context).scale(14) > 21;
              final teams = Column(
                children: [
                  _LineupRow(
                    team: match.home,
                    fallback: 'Equipo local',
                    goals: home,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 37),
                    child: Divider(height: 11, color: mist),
                  ),
                  _LineupRow(
                    team: match.away,
                    fallback: 'Equipo visitante',
                    goals: away,
                  ),
                ],
              );
              final metadata = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: foliage,
                      ),
                      const SizedBox(width: Space.xs),
                      Flexible(
                        child: Text(
                          localKickoff(match),
                          style: const TextStyle(
                            color: forest,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (match.status != null) ...[
                    const SizedBox(height: Space.xs),
                    MatchStatusLabel(match.status),
                  ],
                ],
              );
              final teamPanel = Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: teams),
                  if (home == null) ...[
                    const SizedBox(width: Space.sm),
                    Text('vs', style: scoreType(19, foliage)),
                  ],
                ],
              );
              const arrow = Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: foliage,
              );
              if (stacked) {
                return Column(
                  children: [
                    teamPanel,
                    const Divider(height: 18, color: mist),
                    Row(
                      children: [
                        Expanded(child: metadata),
                        arrow,
                      ],
                    ),
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(child: teamPanel),
                    const SizedBox(width: Space.sm),
                    const VerticalDivider(width: 1, color: mist),
                    const SizedBox(width: Space.sm),
                    SizedBox(width: 90, child: metadata),
                    arrow,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

(int?, int?) _goals(FootballMatch match) {
  if (match.status == 'TIMED' ||
      match.status == 'SCHEDULED' ||
      match.homeGoals == null ||
      match.awayGoals == null) {
    return (null, null);
  }
  return (match.homeGoals, match.awayGoals);
}

class _LineupRow extends StatelessWidget {
  const _LineupRow({
    required this.team,
    required this.fallback,
    required this.goals,
  });

  final Team team;
  final String fallback;
  final int? goals;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Crest(team.crest, size: 29),
      const SizedBox(width: Space.sm),
      Expanded(
        child: Text(
          team.name ?? fallback,
          style: const TextStyle(
            color: forest,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.28,
          ),
        ),
      ),
      if (goals case final value?)
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 22),
          child: Text(
            '$value',
            textAlign: TextAlign.right,
            style: scoreType(25, forest),
          ),
        ),
    ],
  );
}

class Matchup extends StatelessWidget {
  const Matchup(this.match, {super.key});

  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    final (home, away) = _goals(match);
    final score = home == null ? 'vs' : '$home – $away';
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 4, child: _TicketTeam(match.home, home: true)),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(top: 38),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    score,
                    style: scoreType(home == null ? 32 : 53, field),
                  ),
                ),
              ),
            ),
            Expanded(flex: 4, child: _TicketTeam(match.away, home: false)),
          ],
        ),
      ],
    );
  }
}

class _TicketTeam extends StatelessWidget {
  const _TicketTeam(this.team, {required this.home});

  final Team team;
  final bool home;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      children: [
        Crest(
          team.crest,
          size: constraints.maxWidth.clamp(0.0, 64.0),
          onDark: true,
        ),
        const SizedBox(height: Space.sm),
        Text(
          home ? 'Local' : 'Visitante',
          textAlign: TextAlign.center,
          style: editorialLabel.copyWith(color: sage),
        ),
        const SizedBox(height: Space.xs),
        Text(
          team.name ?? (home ? 'Equipo local' : 'Equipo visitante'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: ivory,
            fontSize: 13,
            height: 1.32,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class Crest extends StatelessWidget {
  const Crest(
    this.url, {
    super.key,
    required this.size,
    this.onDark = false,
    this.fallback = Icons.shield_outlined,
  });

  final String? url;
  final double size;
  final bool onDark;
  final IconData fallback;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url ?? '');
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        color: onDark ? ivory.withValues(alpha: .11) : mist,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Center(
        child: Icon(fallback, color: onDark ? sage : foliage, size: size * .55),
      ),
    );
    final Widget content;
    if (uri == null ||
        !uri.hasAuthority ||
        !{'https', 'http'}.contains(uri.scheme)) {
      content = placeholder;
    } else if (uri.path.toLowerCase().endsWith('.svg')) {
      content = SvgPicture.network(
        uri.toString(),
        placeholderBuilder: (_) => placeholder,
        errorBuilder: (_, _, _) => placeholder,
      );
    } else {
      content = Image.network(
        uri.toString(),
        fit: BoxFit.contain,
        frameBuilder: (_, child, frame, sync) =>
            sync || frame != null ? child : placeholder,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return ExcludeSemantics(
      child: SizedBox.square(dimension: size, child: content),
    );
  }
}

class MatchLoading extends StatelessWidget {
  const MatchLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(color: foliage),
        SizedBox(height: Space.lg),
        Text('Consultando encuentros', style: TextStyle(color: muted)),
      ],
    ),
  );
}

class MatchError extends StatelessWidget {
  const MatchError(this.error, {super.key, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _StatePanel(
    artwork: const SizedBox(
      width: 84,
      height: 58,
      child: CustomPaint(painter: EmptyPitchPainter(interrupted: true)),
    ),
    title: 'No pudimos cargar los datos',
    message: switch (error) {
      final MatchFailure failure => failure.message,
      _ => 'No se pudo cargar la información del partido.',
    },
    action: FilledButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh_rounded),
      label: const Text('Reintentar'),
    ),
  );
}

class EmptyMatches extends StatelessWidget {
  const EmptyMatches({super.key, required this.onPickDate});

  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) => _StatePanel(
    artwork: const SizedBox(
      width: 84,
      height: 58,
      child: CustomPaint(painter: EmptyPitchPainter()),
    ),
    title: 'Sin encuentros',
    message: 'No hay partidos programados en esta fecha',
    note: 'Los resultados dependen de las competiciones cubiertas por Football-Data.org.',
    action: FilledButton.icon(
      onPressed: onPickDate,
      icon: const Icon(Icons.calendar_month),
      label: const Text('Cambiar fecha'),
    ),
  );
}

class _StatePanel extends StatelessWidget {
  const _StatePanel({
    required this.artwork,
    required this.title,
    required this.message,
    required this.action,
    this.note,
  });

  final Widget artwork;
  final String title;
  final String message;
  final Widget action;
  final String? note;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Space.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            artwork,
            const SizedBox(height: Space.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: heading(23, forest),
            ),
            const SizedBox(height: Space.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted),
            ),
            if (note case final text?) ...[
              const SizedBox(height: Space.sm),
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ],
            const SizedBox(height: Space.lg),
            action,
          ],
        ),
      ),
    ),
  );
}

class DataCredit extends StatelessWidget {
  const DataCredit({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: Space.xl, horizontal: Space.lg),
    child: Text(
      'Datos de Football-Data.org',
      textAlign: TextAlign.center,
      style: TextStyle(color: muted, fontSize: 12),
    ),
  );
}
