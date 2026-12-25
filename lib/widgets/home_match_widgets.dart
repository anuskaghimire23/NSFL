import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/home_controller.dart';
import '../../utils/app_color.dart';

class FeaturedMatchCard extends StatelessWidget {
  final HomeController controller;

  const FeaturedMatchCard({super.key, required this.controller});

  Map<String, dynamic> get match {
    final value = controller.currentMatch.value;

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  dynamic read(List<String> keys) {
    for (final key in keys) {
      if (match[key] != null) return match[key];
    }
    return null;
  }

  Map<String, dynamic> teamData(List<String> keys) {
    final value = read(keys);

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  String teamName(Map<String, dynamic> team, String fallback) {
    return (team['team_name'] ?? team['name'] ?? team['teamName'] ?? fallback)
        .toString();
  }

  int score(List<String> keys) {
    for (final key in keys) {
      final value = match[key];
      if (value != null) {
        return int.tryParse(value.toString()) ?? 0;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final home = teamData(['home_team', 'homeTeam', 'team_a', 'team1']);

      final away = teamData(['away_team', 'awayTeam', 'team_b', 'team2']);

      final homeName = teamName(home, 'Home Team');
      final awayName = teamName(away, 'Away Team');

      final homeScore = score([
        'home_score',
        'home_team_score',
        'team1_score',
        'score1',
      ]);

      final awayScore = score([
        'away_score',
        'away_team_score',
        'team2_score',
        'score2',
      ]);

      final hasMatch = match.isNotEmpty;

      final location =
          read(['venue', 'location', 'stadium'])?.toString() ?? 'Nepal';

      final status =
          read(['status', 'match_status'])?.toString() ?? 'MATCH CENTER';

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE91E91), Color(0xFFBD0871), Color(0xFF94074D)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColor.primary.withOpacity(0.16),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MatchTag(
                  title: status.toUpperCase(),
                  background: Colors.black.withOpacity(0.20),
                ),
                const Text(
                  'SEASON 2026',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _TeamCircle(
                        name: homeName,
                        team: home,
                        fallbackColor: const Color(0xFF8B1D2A),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        homeName,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      Text(
                        hasMatch ? '$homeScore - $awayScore' : 'VS',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 39,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hasMatch ? status.toUpperCase() : 'MATCH CENTER',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      _TeamCircle(
                        name: awayName,
                        team: away,
                        fallbackColor: const Color(0xFFC92736),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        awayName,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 19),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    location,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _MatchTag extends StatelessWidget {
  final String title;
  final Color background;

  const _MatchTag({required this.title, required this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _TeamCircle extends StatelessWidget {
  final String name;
  final Map<String, dynamic> team;
  final Color fallbackColor;

  const _TeamCircle({
    required this.name,
    required this.team,
    required this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final logo = (team['team_logo'] ?? team['logo'] ?? team['teamLogo'] ?? '')
        .toString();

    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fallbackColor,
        border: Border.all(color: Colors.white, width: 2.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: logo.isNotEmpty
          ? Image.network(
              logo,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _initials(),
            )
          : _initials(),
    );
  }

  Widget _initials() {
    final words = name.trim().split(' ');
    final initials = words
        .take(2)
        .map((word) => word.isEmpty ? '' : word[0])
        .join()
        .toUpperCase();

    return Center(
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 20,
        ),
      ),
    );
  }
}
