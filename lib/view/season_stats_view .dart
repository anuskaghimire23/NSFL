import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/model/season_stats_models.dart';
import '../controller/season_stats_controller.dart';
import '../widgets/stats_widgets .dart';


class SeasonStatsView extends GetView<SeasonStatsController> {
  const SeasonStatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0B0E),
      // Add your app's bottom navigation bar here if this route covers it.
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [Color(0xFF270F1C), Color(0xFF0D0B0E)],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            _header(),
            Expanded(child: Obx(_content)),
          ]),
        ),
      ),
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(children: [
          IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: kCard),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Get.back(), // returns to Home or More
          ),
          const SizedBox(width: 12),
          Text('SEASON STATS', style: condensed(34)),
        ]),
      );

  Widget _content() {
    final s = controller.stats;
    if (s == null) {
      if (controller.isLoading) {
        return const Center(child: CircularProgressIndicator(color: kPink));
      }
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('No match data.', style: body(15)),
          TextButton(onPressed: controller.reload, child: const Text('Retry')),
        ]),
      );
    }
    return RefreshIndicator(
      color: kPink,
      onRefresh: controller.reload,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(children: [
            NumberTile('${s.matches}', 'MATCHES', size: 40),
            const SizedBox(width: 10),
            NumberTile('${s.goals}', 'GOALS', size: 40),
            const SizedBox(width: 10),
            NumberTile(s.goalsPerMatch.toStringAsFixed(2), 'GOALS / MATCH',
                size: 40, color: kPink),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            NumberTile('${s.draws}', 'DRAWS'),
            const SizedBox(width: 10),
            NumberTile('${s.teams.length}', 'TEAMS'),
            const SizedBox(width: 10),
            NumberTile(s.weeksLabel, 'WEEKS'),
          ]),
          if (s.biggestWins.isNotEmpty || s.highestScoring.isNotEmpty) ...[
            const SectionTitle('SEASON RECORDS'),
            ..._records(s),
          ],
          const SectionTitle('TEAM LEADERS'),
          ..._leaders(s),
          const SectionTitle('GOALS SCORED BY TEAM'),
          GoalsByTeam(s.table),
        ],
      ),
    );
  }

  List<Widget> _records(SeasonStats s) {
    final wins = s.biggestWins;
    final high = s.highestScoring;
    final joint = high.length > 1 ? ' (JOINT)' : '';
    return [
      for (final m in wins)
        RecordCard(
          title: [
            'BIGGEST WIN${wins.length > 1 ? ' (JOINT)' : ''}',
            if (high.contains(m)) 'MOST GOALS IN A MATCH',
          ].join(' · '),
          match: m,
          teams: s.teams,
          detail: high.contains(m)
              ? '${m.margin}-goal margin and ${m.total} goals in total'
              : '${m.margin}-goal margin',
        ),
      for (final m in high.where((m) => !wins.contains(m)))
        RecordCard(
          title: 'MOST GOALS IN A MATCH$joint',
          match: m,
          teams: s.teams,
          detail: '${m.total} goals',
        ),
    ];
  }

  List<Widget> _leaders(SeasonStats s) {
    String more(int n) => n > 1 ? ' +${n - 1}' : '';

    Widget team(String title, List<TeamTotals> list, String Function(TeamTotals) value) =>
        LeaderCard(
          title: title,
          team: list.isEmpty ? null : list.first.team,
          name: list.isEmpty ? '-' : '${list.first.team.name}${more(list.length)}',
          value: list.isEmpty ? '-' : value(list.first),
        );

    Widget row(Widget a, Widget b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [a, const SizedBox(width: 12), b],
          ),
        );

    final scorer = s.topScorers.isEmpty ? null : s.topScorers.first;
    return [
      row(
        team('BEST ATTACK', s.bestAttack, (t) => '${t.scored} goals'),
        team('BEST DEFENCE', s.bestDefence, (t) => '${t.conceded} conceded'),
      ),
      const SizedBox(height: 12),
      row(
        team('MOST WINS', s.mostWins, (t) => '${t.wins} wins'),
        LeaderCard(
          title: 'TOP SCORER',
          team: scorer == null ? null : s.teams[scorer.teamId],
          name: scorer == null ? '-' : '${scorer.name}${more(s.topScorers.length)}',
          value: scorer == null ? '-' : '${scorer.goals} goals',
        ),
      ),
    ];
  }
}