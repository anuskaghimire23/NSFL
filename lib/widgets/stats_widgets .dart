import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nsfl/model/season_stats_models.dart';


const kPink = Color(0xFFFF2E93);
const kCard = Color(0xFF17161B);
const kMuted = Color(0xFF9A98A3);

TextStyle condensed(double size, [Color color = Colors.white]) =>
    GoogleFonts.barlowCondensed(fontSize: size, fontWeight: FontWeight.w700, color: color);

TextStyle body(double size, [Color color = Colors.white, FontWeight w = FontWeight.w500]) =>
    GoogleFonts.barlow(fontSize: size, color: color, fontWeight: w);

class StatsCard extends StatelessWidget {
  const StatsCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(18)),
        child: child,
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 12),
        child: Text(text, style: condensed(24)),
      );
}

class NumberTile extends StatelessWidget {
  const NumberTile(this.value, this.label,
      {super.key, this.size = 26, this.color = Colors.white});
  final String value, label;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: StatsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(child: Text(value, style: condensed(size, color))),
              FittedBox(child: Text(label, style: body(12, kMuted, FontWeight.w700))),
            ],
          ),
        ),
      );
}

class Crest extends StatelessWidget {
  const Crest(this.team, {super.key, this.radius = 18});
  final StatsTeam? team;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initials = Text(team?.shortName ?? '?', style: condensed(radius * .8));
    final logo = team?.logo ?? '';
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFF3A3940),
      child: logo.startsWith('http')
          ? ClipOval(
              child: Image.network(logo,
                  width: radius * 2,
                  height: radius * 2,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => initials),
            )
          : initials,
    );
  }
}

class RecordCard extends StatelessWidget {
  const RecordCard({
    super.key,
    required this.title,
    required this.match,
    required this.teams,
    required this.detail,
  });
  final String title, detail;
  final MatchModel match;
  final Map<String, StatsTeam> teams;

  @override
  Widget build(BuildContext context) {
    // Winner is shown on the left.
    final swap = match.awayScore! > match.homeScore!;
    final left = teams[swap ? match.awayTeamId : match.homeTeamId];
    final right = teams[swap ? match.homeTeamId : match.awayTeamId];
    final ls = swap ? match.awayScore : match.homeScore;
    final rs = swap ? match.homeScore : match.awayScore;
    final week = match.isFinal ? 'Final' : 'Week ${match.week}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: StatsCard(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(title, style: body(12, kPink, FontWeight.w700)),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Crest(left),
                const SizedBox(width: 16),
                Text('$ls - $rs', style: condensed(36)),
                const SizedBox(width: 16),
                Crest(right),
              ],
            ),
            const SizedBox(height: 8),
            Text('${left?.name ?? '-'} vs ${right?.name ?? '-'}',
                textAlign: TextAlign.center, style: body(17, Colors.white, FontWeight.w600)),
            const SizedBox(height: 8),
            Text('$week · $detail', textAlign: TextAlign.center, style: body(14, kMuted)),
          ],
        ),
      ),
    );
  }
}

class LeaderCard extends StatelessWidget {
  const LeaderCard({
    super.key,
    required this.title,
    required this.name,
    required this.team,
    required this.value,
  });
  final String title, name, value;
  final StatsTeam? team;

  @override
  Widget build(BuildContext context) => Expanded(
        child: StatsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: body(12, kMuted, FontWeight.w700)),
              const SizedBox(height: 10),
              Row(children: [
                Crest(team, radius: 15),
                const SizedBox(width: 8),
                Expanded(child: Text(name, style: body(15, Colors.white, FontWeight.w600))),
              ]),
              const Spacer(),
              const SizedBox(height: 8),
              FittedBox(child: Text(value, style: condensed(30, kPink))),
            ],
          ),
        ),
      );
}

class GoalsByTeam extends StatelessWidget {
  const GoalsByTeam(this.table, {super.key});
  final List<TeamTotals> table;

  @override
  Widget build(BuildContext context) {
    final top = table.isEmpty ? 0 : table.first.scored;
    return StatsCard(
      child: Column(
        children: [
          for (final t in table)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Expanded(
                  flex: 5,
                  child: Text(t.team.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 6,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: top == 0 ? 0 : t.scored / top,
                      minHeight: 12,
                      backgroundColor: const Color(0xFF222127),
                      color: t.scored == top ? kPink : kPink.withAlpha(120),
                    ),
                  ),
                ),
                SizedBox(
                  width: 38,
                  child: Text('${t.scored}', textAlign: TextAlign.right, style: condensed(20)),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}