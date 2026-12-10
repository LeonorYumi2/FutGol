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
  _ => 'Estado desconocido',
};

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
      'LIVE' || 'IN_PLAY' => (volt, stadium),
      'FINISHED' || 'AWARDED' => (const Color(0xFFD7E6DB), stadium),
      'POSTPONED' || 'PAUSED' || 'SUSPENDED' =>
        (const Color(0xFFF3E5CB), const Color(0xFF634306)),
      'CANCELLED' => (const Color(0xFFF3DDDA), const Color(0xFF802E29)),
      _ => (mist, stadium),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(title, textAlign: TextAlign.center, style: TextStyle(
        color: ink, fontSize: 12, height: 1.2, fontWeight: FontWeight.w700,
      )),
    );
  }
}

class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match, required this.onTap});

  final FootballMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: paper,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: mist),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, Space.sm),
        child: Column(
          children: [
            Matchup(match),
            const SizedBox(height: Space.sm),
            const Divider(height: 1, color: mist),
            const SizedBox(height: Space.sm),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 16, color: grass),
                const SizedBox(width: 5),
                Expanded(child: Text(localKickoff(match), style: const TextStyle(
                  color: muted, fontSize: 12, fontWeight: FontWeight.w700,
                ))),
                if (match.status != null)
                  Flexible(child: MatchStatusLabel(match.status)),
                const SizedBox(width: Space.xs),
                const Icon(Icons.chevron_right_rounded, size: 21, color: grass),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class Matchup extends StatelessWidget {
  const Matchup(this.match, {super.key, this.featured = false});

  final FootballMatch match;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final score = switch (match.status) {
      'SCHEDULED' || 'TIMED' => 'vs',
      _ when match.homeGoals != null && match.awayGoals != null =>
        '${match.homeGoals} – ${match.awayGoals}',
      _ => 'vs',
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 4, child: _TeamColumn(match.home, featured: featured, home: true)),
        Expanded(flex: 3, child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: featured ? 30 : 9),
            child: Text(
              score,
              textAlign: TextAlign.center,
              style: displayType(
                score == 'vs' ? (featured ? 35 : 26) : (featured ? 54 : 38),
                featured ? volt : stadium,
              ),
            ),
          ),
        )),
        Expanded(flex: 4, child: _TeamColumn(match.away, featured: featured, home: false)),
      ],
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn(this.team, {required this.featured, required this.home});

  final Team team;
  final bool featured;
  final bool home;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.xs),
    child: Column(
      children: [
        if (featured) ...[
          Text(home ? 'LOCAL' : 'VISITANTE',
            style: editorialLabel.copyWith(color: volt), textAlign: TextAlign.center),
          const SizedBox(height: Space.sm),
        ],
        Crest(team.crest, size: featured ? 70 : 44, onDark: featured),
        const SizedBox(height: Space.sm),
        Text(
          team.name ?? (home ? 'Equipo local' : 'Equipo visitante'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: featured ? chalk : stadium,
            fontSize: featured ? 15 : 13,
            height: 1.28,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class Crest extends StatelessWidget {
  const Crest(this.url, {super.key, required this.size, this.onDark = false,
    this.fallback = Icons.shield_outlined});

  final String? url;
  final double size;
  final bool onDark;
  final IconData fallback;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url ?? '');
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        color: onDark ? chalk.withValues(alpha: .11) : mist,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Center(child: Icon(fallback, color: onDark ? volt : grass, size: size * .55)),
    );
    final Widget content;
    if (uri == null || !uri.hasAuthority || !{'https', 'http'}.contains(uri.scheme)) {
      content = placeholder;
    } else if (uri.path.toLowerCase().endsWith('.svg')) {
      content = SvgPicture.network(
        uri.toString(), placeholderBuilder: (_) => placeholder,
        errorBuilder: (_, _, _) => placeholder,
      );
    } else {
      content = Image.network(
        uri.toString(), fit: BoxFit.contain,
        frameBuilder: (_, child, frame, sync) => sync || frame != null ? child : placeholder,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return ExcludeSemantics(child: SizedBox.square(dimension: size, child: content));
  }
}

class MatchLoading extends StatelessWidget {
  const MatchLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(color: grass),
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
    artwork: const Icon(Icons.error_outline_rounded, color: grass, size: 48),
    title: 'No pudimos cargar los datos',
    message: switch (error) {
      final MatchFailure failure => failure.message,
      _ => 'No se pudo cargar la información del partido.',
    },
    action: FilledButton.icon(
      onPressed: onRetry, icon: const Icon(Icons.refresh_rounded),
      label: const Text('Reintentar'),
    ),
  );
}

class EmptyMatches extends StatelessWidget {
  const EmptyMatches({super.key, required this.onPickDate});

  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) => _StatePanel(
    artwork: const EntryReveal(
      child: SizedBox(width: 148, height: 99, child: CustomPaint(painter: EmptyPitchPainter())),
    ),
    title: 'Sin encuentros',
    message: 'No hay partidos programados en esta fecha',
    action: FilledButton.icon(
      onPressed: onPickDate, icon: const Icon(Icons.calendar_month),
      label: const Text('Cambiar fecha'),
    ),
  );
}

class _StatePanel extends StatelessWidget {
  const _StatePanel({required this.artwork, required this.title,
    required this.message, required this.action});

  final Widget artwork;
  final String title;
  final String message;
  final Widget action;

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
            Text(title, textAlign: TextAlign.center, style: displayType(34, stadium)),
            const SizedBox(height: Space.sm),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: muted)),
            const SizedBox(height: Space.lg),
            action,
          ],
        ),
      ),
    ),
  );
}

class EntryReveal extends StatelessWidget {
  const EntryReveal({super.key, required this.child, this.order = 0});

  final Widget child;
  final int order;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final delay = order.clamp(0, 4) * .09;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 290),
      curve: Interval(delay, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(offset: Offset(0, 9 * (1 - value)), child: child),
      ),
    );
  }
}

class DataCredit extends StatelessWidget {
  const DataCredit({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: Space.xl, horizontal: Space.lg),
    child: Text('Datos de Football-Data.org',
      textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
  );
}
