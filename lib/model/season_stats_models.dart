import 'dart:math';

int toInt(dynamic v) => num.tryParse('${v ?? ''}')?.toInt() ?? 0;

class StatsTeam {
  final String id;
  final String name;
  final String logo;

  StatsTeam({required this.id, required this.name, this.logo = ''});

  String get shortName => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join()
      .toUpperCase();
}

/// Reads one raw item of HomeController.matches.
class MatchModel {
  final String homeTeamId, awayTeamId;
  final int? homeScore, awayScore;
  final int week;
  final bool isFinal;
  final String status;

  MatchModel({
    required this.homeTeamId,
    required this.awayTeamId,
    required this.homeScore,
    required this.awayScore,
    required this.week,
    required this.isFinal,
    required this.status,
  });

  // Same status and score rules as HomeController.
  static const _finished = {
    'completed', 'complete', 'finished', 'full_time', 'fulltime', 'ft', 'played',
  };

  factory MatchModel.fromMap(Map m, {required bool isFinal}) {
    final status = '${m['status'] ?? ''}'.toLowerCase().replaceAll(' ', '_');
    int? score(String a, String b) {
      final v = m[a] ?? m[b];
      if (v != null) return num.tryParse('$v')?.toInt();
      // The API sends null instead of 0 in a finished match.
      return _finished.contains(status) ? 0 : null;
    }

    return MatchModel(
      homeTeamId: '${toInt(m['homeTeam']['id'])}',
      awayTeamId: '${toInt(m['awayTeam']['id'])}',
      homeScore: score('scoreHome', 'score_home'),
      awayScore: score('scoreAway', 'score_away'),
      week: toInt(m['week']),
      isFinal: isFinal,
      status: status,
    );
  }

  bool get isPlayed =>
      (status.isEmpty || _finished.contains(status)) &&
      homeScore != null &&
      awayScore != null;

  int get total => homeScore! + awayScore!;
  int get margin => (homeScore! - awayScore!).abs();
}

class ScorerModel {
  final String name;
  final String teamId;
  final int goals;

  ScorerModel({required this.name, required this.teamId, required this.goals});

  // CHECK these keys against point_status_model.dart (Datum).
   factory ScorerModel.fromMap(Map m, Map<int, int> playerTeams) {
    final player = m['player'] is Map ? m['player'] as Map : const {};
    final playerId = toInt(m['player_id'] ?? player['id']);

    return ScorerModel(
      name: '${player['name'] ?? '-'}',
      teamId: '${playerTeams[playerId] ?? ''}',
      goals: toInt(m['goals']),
    );
  }
}

class TeamTotals {
  final StatsTeam team;
  int played = 0, scored = 0, conceded = 0, wins = 0;
  TeamTotals(this.team);
}

/// Everything the screen shows, calculated from backend data.
class SeasonStats {
  final int matches, goals, draws, weeks;
  final bool hasFinal;
  final Map<String, StatsTeam> teams;
  final List<MatchModel> biggestWins;
  final List<MatchModel> highestScoring;
  final List<TeamTotals> table; // sorted by goals scored
  final List<ScorerModel> topScorers; // more than one if tied

  SeasonStats._({
    required this.matches,
    required this.goals,
    required this.draws,
    required this.weeks,
    required this.hasFinal,
    required this.teams,
    required this.biggestWins,
    required this.highestScoring,
    required this.table,
    required this.topScorers,
  });

  double get goalsPerMatch => matches == 0 ? 0 : goals / matches;
  String get weeksLabel => hasFinal ? '$weeks + Final' : '$weeks';

  List<TeamTotals> get _active => table.where((t) => t.played > 0).toList();

  List<TeamTotals> _leaders(int Function(TeamTotals) value, {bool lowest = false}) {
    final list = _active;
    if (list.isEmpty) return [];
    final best = list.map(value).reduce(lowest ? min : max);
    return list.where((t) => value(t) == best).toList();
  }

  List<TeamTotals> get bestAttack => _leaders((t) => t.scored);
  List<TeamTotals> get bestDefence => _leaders((t) => t.conceded, lowest: true);
  List<TeamTotals> get mostWins => _leaders((t) => t.wins);

  factory SeasonStats.from({
    required List<StatsTeam> teams,
    required List<MatchModel> matches,
    required List<ScorerModel> scorers,
  }) {
    final byId = {for (final t in teams) t.id: t};
    final totals = {for (final t in teams) t.id: TeamTotals(t)};
    final played = matches.where((m) => m.isPlayed).toList();
    var goals = 0, draws = 0;

    for (final m in played) {
      goals += m.total;
      if (m.homeScore == m.awayScore) draws++;
      void add(String id, int scored, int conceded) {
        final t = totals[id];
        if (t == null) return;
        t.played++;
        t.scored += scored;
        t.conceded += conceded;
        if (scored > conceded) t.wins++;
      }

      add(m.homeTeamId, m.homeScore!, m.awayScore!);
      add(m.awayTeamId, m.awayScore!, m.homeScore!);
    }

    List<MatchModel> top(int Function(MatchModel) value) {
      if (played.isEmpty) return [];
      final best = played.map(value).reduce(max);
      if (best == 0) return [];
      return played.where((m) => value(m) == best).toList();
    }

    final bestGoals = scorers.fold<int>(0, (a, s) => max(a, s.goals));

    return SeasonStats._(
      matches: played.length,
      goals: goals,
      draws: draws,
      weeks: played.where((m) => !m.isFinal).map((m) => m.week).toSet().length,
      hasFinal: matches.any((m) => m.isFinal),
      teams: byId,
      biggestWins: top((m) => m.margin),
      highestScoring: top((m) => m.total),
      table: totals.values.toList()..sort((a, b) => b.scored.compareTo(a.scored)),
      topScorers: bestGoals == 0 ? [] : scorers.where((s) => s.goals == bestGoals).toList(),
    );
  }
}