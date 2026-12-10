import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/app_theme.dart';
import '../../../core/local_day.dart';
import '../domain/football_match.dart';
import '../domain/get_match_detail.dart';
import '../domain/get_matches_by_date.dart';
import 'match_detail_screen.dart';
import 'match_widgets.dart';
import 'stadium_art.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.getMatchesByDate,
    required this.getMatchDetail,
  });

  final GetMatchesByDate getMatchesByDate;
  final GetMatchDetail getMatchDetail;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _date;
  late Future<List<FootballMatch>> _matches;
  bool _pickerOpen = false;

  @override
  void initState() {
    super.initState();
    _date = LocalDay(DateTime.now()).start;
    _matches = _requestMatches(_date);
  }

  Future<void> _pickDate() async {
    if (_pickerOpen) return;
    _pickerOpen = true;
    try {
      final today = DateTime.now();
      final first = DateTime(today.year, today.month, today.day - 30);
      final last = DateTime(today.year, today.month, today.day + 30);
      final initial = _date.isBefore(first)
          ? first
          : (_date.isAfter(last) ? last : _date);
      final selected = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: first,
        lastDate: last,
        locale: const Locale('es'),
      );
      if (!mounted ||
          selected == null ||
          DateUtils.isSameDay(selected, _date)) {
        return;
      }
      setState(() {
        _date = selected;
        _matches = _requestMatches(_date);
      });
    } finally {
      _pickerOpen = false;
    }
  }

  Future<List<FootballMatch>> _requestMatches(DateTime date) {
    // FutureBuilder may subscribe after an immediate failure on a date change.
    return widget.getMatchesByDate(date)..ignore();
  }

  void _retry(Future<List<FootballMatch>> failed) {
    if (!identical(_matches, failed)) return;
    final next = _requestMatches(_date);
    setState(() {
      _matches = next;
    });
  }

  void _openMatch(FootballMatch match) {
    Navigator.push<void>(
      context,
      MatchDetailRoute(
        reduceMotion: MediaQuery.disableAnimationsOf(context),
        builder: (_) => MatchDetailScreen(
          id: match.id,
          getMatchDetail: widget.getMatchDetail,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = _matches;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: heritageSystemBars,
      child: Scaffold(
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: FutureBuilder<List<FootballMatch>>(
                future: request,
                builder: (context, snapshot) {
                  final done = snapshot.connectionState == ConnectionState.done;
                  final matches = done ? snapshot.data : null;
                  return CustomScrollView(
                    key: ValueKey(_date),
                    slivers: [
                      SliverToBoxAdapter(
                        child: _HomeHeader(
                          date: _date,
                          count: matches?.length,
                          onPickDate: _pickDate,
                        ),
                      ),
                      if (matches != null && matches.isNotEmpty)
                        _MatchGroups(
                          key: ObjectKey(matches),
                          matches: matches,
                          onOpen: _openMatch,
                        )
                      else
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: !done
                              ? const MatchLoading()
                              : snapshot.hasError
                              ? MatchError(
                                  snapshot.error,
                                  onRetry: () => _retry(request),
                                )
                              : EmptyMatches(onPickDate: _pickDate),
                        ),
                      const SliverToBoxAdapter(child: DataCredit()),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.date,
    required this.count,
    required this.onPickDate,
  });

  final DateTime date;
  final int? count;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.isSameDay(date, DateTime.now());
    final dateLabel = DateFormat('EEEE, d MMM yyyy', 'es').format(date);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.xs,
          Space.lg,
          Space.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                PitchMark(),
                SizedBox(width: Space.sm),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      text: 'Fut',
                      style: TextStyle(
                        color: forest,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                      ),
                      children: [
                        TextSpan(
                          text: 'GOL',
                          style: TextStyle(color: foliage),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: forest,
                child: Stack(
                  children: [
                    const Positioned.fill(child: StadiumPitch(compact: true)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Space.lg,
                        Space.md,
                        Space.lg,
                        Space.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            today ? 'Partidos de hoy' : 'Partidos del día',
                            style: heading(25, ivory),
                          ),
                          if (count case final total?) ...[
                            const SizedBox(height: Space.xs),
                            Text(
                              total == 1 ? '1 encuentro' : '$total encuentros',
                              style: const TextStyle(
                                color: field,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          const SizedBox(height: Space.md),
                          Material(
                            color: sage,
                            borderRadius: BorderRadius.circular(7),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: onPickDate,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: Space.md,
                                    vertical: Space.sm,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_month,
                                        size: 19,
                                        color: forest,
                                      ),
                                      const SizedBox(width: Space.sm),
                                      Expanded(
                                        child: Text(
                                          dateLabel,
                                          style: const TextStyle(
                                            color: forest,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 20,
                                        color: forest,
                                      ),
                                    ],
                                  ),
                                ),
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
          ],
        ),
      ),
    );
  }
}

class _MatchGroups extends StatelessWidget {
  const _MatchGroups({super.key, required this.matches, required this.onOpen});

  final List<FootballMatch> matches;
  final ValueChanged<FootballMatch> onOpen;

  @override
  Widget build(BuildContext context) {
    final groups = <Object, List<FootballMatch>>{};
    for (final match in matches) {
      (groups[match.competitionId ?? competitionName(match)] ??= []).add(match);
    }
    final rows = <Widget>[];
    for (final group in groups.values) {
      rows.add(_CompetitionHeading(group: group));
      for (final match in group) {
        rows.add(
          Padding(
            key: ValueKey(match.id),
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: MatchCard(match: match, onTap: () => onOpen(match)),
          ),
        );
      }
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, 0),
      sliver: SliverList.list(children: rows),
    );
  }
}

class _CompetitionHeading extends StatelessWidget {
  const _CompetitionHeading({required this.group});

  final List<FootballMatch> group;

  @override
  Widget build(BuildContext context) {
    final emblem = group
        .map((match) => match.competitionEmblem)
        .nonNulls
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md, bottom: Space.sm),
      child: Row(
        children: [
          Crest(emblem, size: 24, fallback: Icons.emoji_events_outlined),
          const SizedBox(width: Space.sm),
          Flexible(
            child: Text(
              competitionName(group.first),
              style: heading(16, forest),
            ),
          ),
        ],
      ),
    );
  }
}
