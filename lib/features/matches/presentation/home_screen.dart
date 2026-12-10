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
    _matches = widget.getMatchesByDate(_date);
  }

  Future<void> _pickDate() async {
    if (_pickerOpen) return;
    _pickerOpen = true;
    try {
      final today = DateTime.now();
      final first = DateTime(today.year, today.month, today.day - 30);
      final last = DateTime(today.year, today.month, today.day + 30);
      final initial = _date.isBefore(first) ? first : (_date.isAfter(last) ? last : _date);
      final selected = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: first,
        lastDate: last,
        locale: const Locale('es'),
      );
      if (!mounted || selected == null || DateUtils.isSameDay(selected, _date)) return;
      setState(() {
        _date = selected;
        _matches = widget.getMatchesByDate(_date);
      });
    } finally {
      _pickerOpen = false;
    }
  }

  void _retry(Future<List<FootballMatch>> failed) {
    if (!identical(_matches, failed)) return;
    setState(() => _matches = widget.getMatchesByDate(_date));
  }

  void _openMatch(FootballMatch match) {
    Navigator.push<void>(
      context,
      MatchDetailRoute(
        reduceMotion: MediaQuery.disableAnimationsOf(context),
        builder: (_) => MatchDetailScreen(id: match.id, getMatchDetail: widget.getMatchDetail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = _matches;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: stadiumSystemBars,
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
                    SliverToBoxAdapter(child: _HomeHeader(
                      date: _date, count: matches?.length, onPickDate: _pickDate,
                    )),
                    if (matches != null && matches.isNotEmpty)
                      _MatchGroups(key: ObjectKey(matches), matches: matches, onOpen: _openMatch)
                    else
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: !done
                            ? const MatchLoading()
                            : snapshot.hasError
                                ? MatchError(snapshot.error, onRetry: () => _retry(request))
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
  const _HomeHeader({required this.date, required this.count, required this.onPickDate});

  final DateTime date;
  final int? count;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.isSameDay(date, DateTime.now());
    final dateLabel = DateFormat('EEEE, d MMM yyyy', 'es').format(date);
    return ColoredBox(
      color: stadium,
      child: SafeArea(
        bottom: false,
        child: ClipRect(
          child: Stack(
            children: [
              const Positioned.fill(child: StadiumPitch(compact: true)),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      const PitchMark(),
                      const SizedBox(width: Space.sm),
                      Text.rich(TextSpan(
                        text: 'Fut', style: displayType(32, chalk),
                        children: const [TextSpan(text: 'GOL', style: TextStyle(color: volt))],
                      )),
                    ]),
                    const SizedBox(height: Space.lg),
                    Text('MATCHDAY', style: editorialLabel.copyWith(color: volt)),
                    const SizedBox(height: Space.xs),
                    Text(today ? 'Partidos de hoy' : 'Partidos del día',
                      style: displayType(42, chalk)),
                    if (count case final total?) ...[
                      const SizedBox(height: Space.xs),
                      Text(total == 1 ? '1 encuentro' : '$total encuentros',
                        style: const TextStyle(color: chalk, fontSize: 12)),
                    ],
                    const SizedBox(height: Space.md),
                    Material(
                      color: volt,
                      borderRadius: BorderRadius.circular(8),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onPickDate,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.md),
                          child: Row(children: [
                            const Icon(Icons.calendar_month, color: stadium, size: 22),
                            const SizedBox(width: Space.sm),
                            Expanded(child: AnimatedSwitcher(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero : const Duration(milliseconds: 200),
                              layoutBuilder: (current, previous) => Stack(
                                alignment: Alignment.centerLeft,
                                children: [...previous, ?current],
                              ),
                              child: Text(
                                dateLabel, key: ValueKey(date),
                                style: const TextStyle(color: stadium, fontSize: 14,
                                  fontWeight: FontWeight.w700),
                              ),
                            )),
                            const Icon(Icons.keyboard_arrow_down_rounded, color: stadium),
                          ]),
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
    var order = 0;
    for (final group in groups.values) {
      rows.add(_CompetitionHeading(group: group));
      for (final match in group) {
        rows.add(Padding(
          key: ValueKey(match.id),
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: EntryReveal(order: order++, child: MatchCard(
            match: match,
            onTap: () => onOpen(match),
          )),
        ));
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
    final emblem = group.map((match) => match.competitionEmblem).nonNulls.firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg, bottom: Space.md),
      child: Row(children: [
        Crest(emblem, size: 28, fallback: Icons.emoji_events_outlined),
        const SizedBox(width: Space.sm),
        Flexible(child: Text(competitionName(group.first), style: displayType(24, stadium))),
      ]),
    );
  }
}
