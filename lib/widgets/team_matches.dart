// lib/widgets/team_matches.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nsfl/controller/team_detail_controller.dart';
import 'package:nsfl/model/match_model.dart';
import 'package:nsfl/model/team_model.dart';
import 'package:nsfl/widgets/team_ui.dart';

// Colours and fonts for the Matches tab only, taken from the Figma design.
const _pink = Color(0xFFFF2D92);
const _green = Color(0xFF22C55E);
const _amber = Color(0xFFF5A614);
const _red = Color(0xFFEF4444);
const _box = Color(0xFF18171B);
const _grey = Color(0xFF9A98A0);
const _light = Color(0xFFD1D0D6);

// Numbers: Barlow Condensed. Words: Barlow.
TextStyle _number(double size, [Color color = Colors.white]) =>
    GoogleFonts.barlowCondensed(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.1,
    );

TextStyle _text(double size, Color color, FontWeight weight,
        [double spacing = 0]) =>
    GoogleFonts.barlow(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: spacing,
      height: 1.2,
    );

// "SAGARMATHA FC" -> "Sagarmatha FC". Abbreviations stay in capitals.
String _displayName(String name) {
  const keep = {'FC', 'LA', 'RBS', 'DAV', 'GEMS'};
  return name.split(' ').where((w) => w.isNotEmpty).map((w) {
    final upper = w.toUpperCase();
    if (keep.contains(upper)) return upper;
    return upper[0] + w.substring(1).toLowerCase();
  }).join(' ');
}

/// Compact header from the design, used on the Matches tab only.
class TeamMatchesHeader extends StatelessWidget {
  final Doc team;
  final TeamDetailController controller;

  const TeamMatchesHeader({
    super.key,
    required this.team,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final season = controller.season;
      final players = '${controller.squad.length} players';

      // Shrinks a long line to fit, so it is never cut off.
      Widget line(String text, TextStyle style) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(text, style: style),
          );

      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _box,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            TeamBadge(name: team.teamName ?? '-', size: 62, border: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  line(
                    '${(team.stadium ?? '-').toUpperCase()} · '
                    'EST. ${team.foundedYear ?? '-'}',
                    _text(15, Colors.white, FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  line(
                    season == null ? players : 'Season $season · $players',
                    _text(13, _grey, FontWeight.w400),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: () => TeamUi.comingSoon('Follow'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _pink,
                side: const BorderSide(color: _pink),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 36),
              ),
              icon: const Icon(Icons.notifications_none_rounded, size: 17),
              label: Text('Follow', style: _text(13, _pink, FontWeight.w700)),
            ),
          ],
        ),
      );
    });
  }
}

/// Coloured initials circle, as in the design.
class TeamBadge extends StatelessWidget {
  final String name;
  final double size;
  final bool border;

  const TeamBadge({
    super.key,
    required this.name,
    this.size = 26,
    this.border = false,
  });

  static const _colors = {
    'daffey': Color(0xFFB45309),
    'thunderbolts': Color(0xFF1E3A8A),
    'rhinos': Color(0xFFEA580C),
    'sagarmatha': Color(0xFF15803D),
    'eagles': Color(0xFF4338CA),
    'dragons': Color(0xFF7F1D1D),
    'pandas': Color(0xFFDC2626),
    'kanjirowa': Color(0xFF2563EB),
  };

  @override
  Widget build(BuildContext context) {
    final lower = name.toLowerCase();
    var color = const Color(0xFF4B5563);
    for (final entry in _colors.entries) {
      if (lower.contains(entry.key)) color = entry.value;
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: border ? Border.all(color: Colors.white, width: 3) : null,
      ),
      child: Text(
        lower.contains('sagarmatha') ? 'SG' : TeamUi.initials(name),
        style: _number(size * 0.42),
      ),
    );
  }
}

class TeamMatchesTab extends StatelessWidget {
  final TeamDetailController controller;

  const TeamMatchesTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final matches = controller.teamMatches;

      if (controller.matchesLoading.value ||
          controller.matchesError.value.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.all(30),
          child: StateMessage(
            loading: controller.matchesLoading.value,
            message: controller.matchesError.value,
            onRetry: controller.getMatches,
          ),
        );
      }

      if (matches.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(30),
          child: Center(
            child: Text('No matches found',
                style: TeamUi.body(14, TeamUi.grey)),
          ),
        );
      }

      final stats = controller.stats;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _stat('${stats.played}', 'P', Colors.white),
              _stat('${stats.won}', 'W', _green),
              _stat('${stats.drawn}', 'D', _amber),
              _stat('${stats.lost}', 'L', _red),
              _stat('${stats.points}', 'PTS', _pink, last: true),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 12),
            child: Text(
              'SEASON ${controller.season ?? ''} · ALL MATCHES',
              style: _text(13, _grey, FontWeight.w700, 1.5),
            ),
          ),
          for (final match in matches) _card(match),
        ],
      );
    });
  }

  Widget _stat(String value, String label, Color color, {bool last = false}) {
    return Expanded(
      child: Container(
        height: 68,
        margin: EdgeInsets.only(right: last ? 0 : 9),
        decoration: BoxDecoration(
          color: _box,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: _number(28, color)),
            const SizedBox(height: 2),
            Text(label, style: _text(11, _grey, FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _card(MatchModel match) {
    final home = controller.isHome(match);
    final opponent = home ? match.away : match.home;
    // This team's goals always come first.
    final ours = home ? match.homeScore : match.awayScore;
    final theirs = home ? match.awayScore : match.homeScore;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: _box,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: match.isFinal ? _pink : Colors.transparent),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 38,
            child: Column(
              children: [
                Text(match.isFinal ? 'GF' : 'WK',
                    style: _text(10, _grey, FontWeight.w700, 1)),
                if (!match.isFinal) ...[
                  const SizedBox(height: 2),
                  Text('${match.week}', style: _number(24, _light)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TeamBadge(name: opponent),
                    const SizedBox(width: 10),
                    Expanded(
                      // Shrinks long names slightly instead of cutting them.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${home ? 'vs' : 'at'} ${_displayName(opponent)}',
                          style: _text(15, Colors.white, FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  '${home ? 'Home' : 'Away'} · Dhapakhel, Lalitpur',
                  style: _text(12, _grey, FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(match.completed ? '$ours - $theirs' : 'VS',
                  style: _number(24)),
              if (match.completed) _resultTag(ours!, theirs!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultTag(int ours, int theirs) {
    final label = ours > theirs ? 'W' : (ours == theirs ? 'D' : 'L');
    final color = ours > theirs ? _green : (ours == theirs ? _amber : _red);

    return Container(
      width: 24,
      height: 20,
      margin: const EdgeInsets.only(top: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: _text(11, color, FontWeight.w800)),
    );
  }
}