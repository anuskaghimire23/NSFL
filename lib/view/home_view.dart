
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/home_controller.dart';
import '../model/point_status_model.dart';
import '../model/points_table_model.dart';
import '../model/sponsor_model.dart';
import '../utils/dio_connector.dart';
import '../utils/app_color.dart';

// ============================================================
// HOME VIEW
// ============================================================

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late HomeController controller;

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HomeController>();
  }

  void showComingSoon(String feature) {
    Get.snackbar(
      feature,
      '$feature section is coming soon.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF211C25),
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,

      // FIXED HEADER + SCROLLABLE CONTENT
      body: SafeArea(
        child: Column(
          children: [

            const HomeHeader(),

            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.getHomeData,
                color: AppColor.primary,
                backgroundColor: const Color(0xFF211C25),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const SizedBox(height: 18),

                      // FEATURED MATCH
                      FeaturedMatchCard(controller: controller),

                      const SizedBox(height: 20),

                      // QUICK NAVIGATION
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            _QuickAction(
                              icon: Icons.calendar_month_rounded,
                              title: 'Fixtures',
                              onTap: () => showComingSoon('Fixtures'),
                            ),
                            const SizedBox(width: 12),
                            _QuickAction(
                              icon: Icons.track_changes_rounded,
                              title: 'Results',
                              onTap: () => showComingSoon('Results'),
                            ),
                            const SizedBox(width: 12),
                            _QuickAction(
                              icon: Icons.emoji_events_rounded,
                              title: 'Table',
                              onTap: () => showComingSoon('Table'),
                            ),
                            const SizedBox(width: 12),
                            _QuickAction(
                              icon: Icons.groups_rounded,
                              title: 'Teams',
                              onTap: () => showComingSoon('Teams'),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 27),

                      // LEAGUE STANDINGS
                      LeagueStandingsSection(
                        controller: controller,
                      ),

                      const SizedBox(height: 25),

                      // SEASON STATS
                      SeasonStatsSection(
                        controller: controller,
                      ),

                      const SizedBox(height: 25),

                      // UPCOMING MATCHES
                      UpcomingMatchesSection(
                        controller: controller,
                      ),

                      const SizedBox(height: 25),

                      // TOP SCORERS
                      TopScorersSection(
                        controller: controller,
                      ),

                      const SizedBox(height: 28),

                      // SPONSORS
                      SponsorsSection(
                        controller: controller,
                      ),

                      const SizedBox(height: 28),

                      // MATCH HIGHLIGHTS
                      HighlightsSection(
                        controller: controller,
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // FIXED BOTTOM NAVIGATION
      bottomNavigationBar: _BottomNavigation(
        selectedIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });

          if (index != 0) {
            showComingSoon(
              ['Home', 'Fixtures', 'Table', 'Teams', 'More'][index],
            );
          }
        },
      ),
    );
  }
}

// ============================================================
// HOME HEADER
// ============================================================

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1C0D18),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [

          // NSFL LOGO
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: AppColor.primary,
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: const Text(
              'NSFL',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // TITLE AND TAGLINE
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nepal School Football League',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'WHERE TALENT MEETS OPPORTUNITY',
                  maxLines: 1,
                  style: TextStyle(
                    color: AppColor.primary,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 7),

          // SEARCH
          IconButton(
            onPressed: () {
              Get.snackbar(
                'Search',
                'Search feature is coming soon.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            icon: const Icon(
              Icons.search_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),

          // LIVE BUTTON
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: AppColor.primary.withOpacity(0.17),
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.live_tv_rounded,
                  color: AppColor.primary,
                  size: 17,
                ),
                SizedBox(width: 5),
                Text(
                  'Live',
                  style: TextStyle(
                    color: AppColor.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FEATURED MATCH CARD
// ============================================================

class FeaturedMatchCard extends StatelessWidget {
  final HomeController controller;

  const FeaturedMatchCard({
    super.key,
    required this.controller,
  });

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
    return (team['team_name'] ??
            team['name'] ??
            team['teamName'] ??
            fallback)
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
      final home = teamData([
        'home_team',
        'homeTeam',
        'team_a',
        'team1',
      ]);

      final away = teamData([
        'away_team',
        'awayTeam',
        'team_b',
        'team2',
      ]);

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

      final location = read([
        'venue',
        'location',
        'stadium',
      ])?.toString() ?? 'Nepal';

      final status = read([
        'status',
        'match_status',
      ])?.toString() ?? 'MATCH CENTER';

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE91E91),
              Color(0xFFBD0871),
              Color(0xFF94074D),
            ],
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

            // MATCH LABELS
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

            // TEAMS AND SCORE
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
                        hasMatch
                            ? '$homeScore - $awayScore'
                            : 'VS',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 39,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hasMatch
                            ? status.toUpperCase()
                            : 'MATCH CENTER',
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

            // LOCATION
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_on,
                  color: Colors.white,
                  size: 19,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    location,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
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

  const _MatchTag({
    required this.title,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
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
    final logo = (team['team_logo'] ??
            team['logo'] ??
            team['teamLogo'] ??
            '')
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

// ============================================================
// QUICK ACTION CARDS
// ============================================================

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: const Color(0xFF17141B),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColor.primary.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: AppColor.primary,
                  size: 25,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SECTION TITLE
// ============================================================

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _SectionTitle({
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
        if (action != null)
          InkWell(
            onTap: onAction,
            child: Text(
              action!,
              style: const TextStyle(
                color: AppColor.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

// ============================================================
// LEAGUE STANDINGS
// ============================================================

class LeagueStandingsSection extends StatelessWidget {
  final HomeController controller;

  const LeagueStandingsSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              const Expanded(
                child: _SectionTitle(
                  title: 'League Standings',
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColor.primary,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      color: Colors.black,
                      size: 16,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Season 2026',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.black,
                      size: 17,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          const Text(
            'Points table',
            style: TextStyle(
              color: AppColor.grey,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 17),

          Obx(() {
            if (controller.pointsTable.isEmpty) {
              return _EmptyCard(
                message: 'No league standings available.',
              );
            }

            final teams = controller.pointsTable.take(4).toList();

            return Container(
              padding: const EdgeInsets.fromLTRB(13, 15, 13, 10),
              decoration: BoxDecoration(
                color: const Color(0xFF17141B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [

                  const Row(
                    children: [
                      SizedBox(
                        width: 27,
                        child: Text(
                          '#',
                          style: _tableHeaderStyle,
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: Text(
                          'TEAM',
                          style: _tableHeaderStyle,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'P',
                          textAlign: TextAlign.center,
                          style: _tableHeaderStyle,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'GD',
                          textAlign: TextAlign.center,
                          style: _tableHeaderStyle,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'PTS',
                          textAlign: TextAlign.center,
                          style: _tableHeaderStyle,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 13),

                  ...List.generate(teams.length, (index) {
                    final team = teams[index];

                    final gd = team.goalsFor - team.goalsAgainst;

                    return _StandingsRow(
                      index: index + 1,
                      team: team,
                      goalDifference: gd,
                    );
                  }),
                ],
              ),
            );
          }),

          const SizedBox(height: 12),

          Center(
            child: TextButton(
              onPressed: () {
                Get.snackbar(
                  'League Table',
                  'Full standings page is coming soon.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              child: const Text(
                'View full table',
                style: TextStyle(
                  color: AppColor.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const TextStyle _tableHeaderStyle = TextStyle(
  color: AppColor.grey,
  fontSize: 10,
  fontWeight: FontWeight.w800,
  letterSpacing: 0.5,
);

class _StandingsRow extends StatelessWidget {
  final int index;
  final PointsTableModel team;
  final int goalDifference;

  const _StandingsRow({
    required this.index,
    required this.team,
    required this.goalDifference,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [

          SizedBox(
            width: 27,
            child: Text(
              '$index',
              style: TextStyle(
                color: index == 1
                    ? AppColor.primary
                    : AppColor.grey,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),

          Expanded(
            flex: 5,
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2A2029),
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: team.team.teamLogo.isNotEmpty
                      ? Image.network(
                          team.team.teamLogo,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) {
                            return _teamInitial(team.team.teamName);
                          },
                        )
                      : _teamInitial(team.team.teamName),
                ),

                const SizedBox(width: 9),

                Expanded(
                  child: Text(
                    team.team.teamName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Text(
              '${team.matchPlayed}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColor.grey,
                fontSize: 12,
              ),
            ),
          ),

          Expanded(
            child: Text(
              goalDifference >= 0
                  ? '+$goalDifference'
                  : '$goalDifference',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF22C55E),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),

          Expanded(
            child: Text(
              '${team.points}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColor.primary,
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _teamInitial(String name) {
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
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

// ============================================================
// SEASON STATISTICS
// ============================================================

class SeasonStatsSection extends StatelessWidget {
  final HomeController controller;

  const SeasonStatsSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Obx(() {

        final totalMatches = controller.pointsTable.fold<int>(
          0,
          (sum, item) => sum + item.matchPlayed,
        ) ~/ 2;

        final totalGoals = controller.pointsTable.fold<int>(
          0,
          (sum, item) => sum + item.goalsFor,
        ) ~/ 2;

        final average = totalMatches == 0
            ? '0.00'
            : (totalGoals / totalMatches).toStringAsFixed(2);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            _SectionTitle(
              title: 'Season Stats',
              action: 'See all',
              onAction: () {},
            ),

            const SizedBox(height: 17),

            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: '$totalMatches',
                    label: 'MATCHES',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    value: '$totalGoals',
                    label: 'GOALS',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    value: average,
                    label: 'GOALS / MATCH',
                    highlight: true,
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final bool highlight;

  const _StatCard({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 98,
      decoration: BoxDecoration(
        color: const Color(0xFF17141B),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: highlight ? AppColor.primary : Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColor.grey,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// UPCOMING MATCHES
// ============================================================

class UpcomingMatchesSection extends StatelessWidget {
  final HomeController controller;

  const UpcomingMatchesSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const _SectionTitle(
            title: 'Upcoming Matches',
          ),

          const SizedBox(height: 5),

          const Text(
            "Current week's fixtures",
            style: TextStyle(
              color: AppColor.grey,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 15),

          Obx(() {
            final upcoming = controller.upcomingMatch.value;

            final hasUpcoming = upcoming != null &&
                (upcoming is! List || upcoming.isNotEmpty);

            if (!hasUpcoming) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 25,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF17141B),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 35,
                      color: AppColor.grey,
                    ),
                    const SizedBox(height: 13),
                    const Text(
                      'No upcoming matches scheduled.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.grey,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: () {
                        Get.snackbar(
                          'Fixtures',
                          'All fixtures page is coming soon.',
                        );
                      },
                      icon: const SizedBox.shrink(),
                      label: const Text(
                        'View All Fixtures  ›',
                        style: TextStyle(
                          color: AppColor.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            // The API response is displayed without inventing
            // match names or dates. Its schema can be mapped once verified.
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF17141B),
                borderRadius: BorderRadius.circular(19),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.sports_soccer_rounded,
                    color: AppColor.primary,
                    size: 30,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Upcoming fixtures available',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    upcoming is List
                        ? '${upcoming.length} upcoming matches'
                        : 'Upcoming match information received',
                    style: const TextStyle(
                      color: AppColor.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ============================================================
// TOP SCORERS
// ============================================================

class TopScorersSection extends StatelessWidget {
  final HomeController controller;

  const TopScorersSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const _SectionTitle(
            title: 'Top Scorers',
            action: 'See all',
          ),

          const SizedBox(height: 6),

          const Text(
            'These names are just getting started.',
            style: TextStyle(
              color: AppColor.grey,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 15),

          Obx(() {
            if (controller.players.isEmpty) {
              return const _EmptyCard(
                message: 'No player statistics available.',
              );
            }

            final count = controller.players.length < 3
                ? controller.players.length
                : 3;

            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF17141B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: List.generate(count, (index) {
                  final Datum player = controller.players[index];

                  String teamName = player.team?.teamName ?? '-';
                  String teamLogo = player.team?.teamLogo ?? '';

                  final playerId = player.player?.id;

                  if (playerId != null) {
                    final teamId =
                        controller.playerTeamIdMap[playerId];

                    if (teamId != null) {
                      final matchingTeams = controller.pointsTable
                          .where((item) => item.team.id == teamId);

                      if (matchingTeams.isNotEmpty) {
                        teamName = matchingTeams.first.team.teamName;
                        teamLogo = matchingTeams.first.team.teamLogo;
                      }
                    }
                  }

                  return _TopScorerRow(
                    rank: index + 1,
                    name: player.player?.name ?? 'Unknown Player',
                    image: player.player?.image ?? '',
                    teamName: teamName,
                    teamLogo: teamLogo,
                    goals: player.goals ?? 0,
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TopScorerRow extends StatelessWidget {
  final int rank;
  final String name;
  final String image;
  final String teamName;
  final String teamLogo;
  final int goals;

  const _TopScorerRow({
    required this.rank,
    required this.name,
    required this.image,
    required this.teamName,
    required this.teamLogo,
    required this.goals,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [

          SizedBox(
            width: 30,
            child: Text(
              '$rank',
              style: TextStyle(
                color: rank == 1 ? AppColor.primary : AppColor.grey,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          Container(
            width: 43,
            height: 43,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF29242E),
            ),
            clipBehavior: Clip.antiAlias,
            child: image.isNotEmpty
                ? Image.network(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.person,
                        color: Colors.white70,
                      );
                    },
                  )
                : const Icon(
                    Icons.person,
                    color: Colors.white70,
                  ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    if (teamLogo.isNotEmpty)
                      Image.network(
                        teamLogo,
                        width: 17,
                        height: 17,
                        errorBuilder: (_, __, ___) {
                          return const Icon(
                            Icons.shield,
                            size: 14,
                            color: AppColor.primary,
                          );
                        },
                      )
                    else
                      const Icon(
                        Icons.shield,
                        size: 14,
                        color: AppColor.primary,
                      ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        teamName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColor.grey,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Column(
            children: [
              Text(
                '$goals',
                style: const TextStyle(
                  color: Color(0xFF22C55E),
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                'GOALS',
                style: TextStyle(
                  color: AppColor.grey,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SPONSORS
// ============================================================

class SponsorsSection extends StatelessWidget {
  final HomeController controller;

  const SponsorsSection({
    super.key,
    required this.controller,
  });

  String getLogo(Doc sponsor) {
    String logo = sponsor.logo?.url ?? '';

    if (logo.isNotEmpty && !logo.startsWith('http')) {
      logo = DioConnector.dio.options.baseUrl
              .replaceAll('/api/', '/') +
          logo;
    }

    return logo;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const _SectionTitle(
            title: 'Our Partners',
            action: 'See all',
          ),

          const SizedBox(height: 17),

          Obx(() {
            if (controller.sponsors.isEmpty) {
              return const _EmptyCard(
                message: 'Our partners will appear here.',
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.sponsors.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 16,
                childAspectRatio: 1.12,
              ),
              itemBuilder: (context, index) {
                final sponsor = controller.sponsors[index];
                final logo = getLogo(sponsor);

                return Column(
                  children: [

                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: logo.isNotEmpty
                            ? Image.network(
                                logo,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) {
                                  return const Icon(
                                    Icons.business,
                                    color: Colors.black54,
                                    size: 30,
                                  );
                                },
                              )
                            : const Icon(
                                Icons.business,
                                color: Colors.black54,
                                size: 30,
                              ),
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      sponsor.name ?? 'Partner',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColor.grey,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              },
            );
          }),

          const SizedBox(height: 17),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                Get.snackbar(
                  'Become a Sponsor',
                  'Sponsor registration is coming soon.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'Become a Sponsor 2026',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MATCH HIGHLIGHTS
// ============================================================

class HighlightsSection extends StatelessWidget {
  final HomeController controller;

  const HighlightsSection({
    super.key,
    required this.controller,
  });

  String valueOf(dynamic item, List<String> keys) {
    if (item is Map) {
      for (final key in keys) {
        if (item[key] != null) return item[key].toString();
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const _SectionTitle(
            title: 'Match Highlights',
            action: 'View all',
          ),

          const SizedBox(height: 6),

          const Text(
            'Catch the action you missed — every goal, every cheer.',
            style: TextStyle(
              color: AppColor.grey,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 16),

          Obx(() {
            if (controller.headlines.isEmpty) {
              return const _EmptyCard(
                message: 'No match highlights available yet.',
              );
            }

            final headline = controller.headlines.first;

            final title = valueOf(
              headline,
              ['title', 'name', 'headline'],
            );

            final imageUrl = valueOf(
              headline,
              ['image', 'image_url', 'thumbnail', 'thumbnail_url'],
            );

            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFF17141B),
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // VIDEO THUMBNAIL
                  SizedBox(
                    width: double.infinity,
                    height: 205,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [

                        if (imageUrl.isNotEmpty)
                          Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return _highlightBackground();
                            },
                          )
                        else
                          _highlightBackground(),

                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColor.primary.withOpacity(0.35),
                                Colors.deepPurple.withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),

                        const Center(
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.play_arrow_rounded,
                              size: 43,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(17),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          title.isNotEmpty
                              ? title
                              : 'Match Highlights',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF24212B),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.play_circle_outline,
                                color: AppColor.primary,
                              ),
                              SizedBox(width: 9),
                              Text(
                                'Watch Highlight',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _highlightBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFD41480),
            Color(0xFF321B69),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// EMPTY CARD
// ============================================================

class _EmptyCard extends StatelessWidget {
  final String message;

  const _EmptyCard({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF17141B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColor.grey,
          fontSize: 13,
        ),
      ),
    );
  }
}

// ============================================================
// BOTTOM NAVIGATION
// ============================================================

class _BottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomNavigation({
    required this.selectedIndex,
    required this.onTap,
  });

  static const List<IconData> icons = [
    Icons.home_outlined,
    Icons.calendar_month_outlined,
    Icons.emoji_events_outlined,
    Icons.groups_outlined,
    Icons.menu_rounded,
  ];

  static const List<String> labels = [
    'Home',
    'Fixtures',
    'Table',
    'Teams',
    'More',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF17141B),
        border: Border(
          top: BorderSide(
            color: Color(0xFF302A34),
            width: 0.7,
          ),
        ),
      ),
      padding: const EdgeInsets.only(
        top: 10,
        bottom: 8,
      ),
      child: Row(
        children: List.generate(icons.length, (index) {
          final isSelected = selectedIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  Icon(
                    icons[index],
                    size: 27,
                    color: isSelected
                        ? AppColor.primary
                        : AppColor.grey,
                  ),

                  const SizedBox(height: 4),

                  Text(
                    labels[index],
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected
                          ? AppColor.primary
                          : AppColor.grey,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
