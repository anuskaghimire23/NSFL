
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/home_controller.dart';
import '../../model/points_table_model.dart';
import '../../utils/app_color.dart';
import 'home_common_widgets.dart';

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
                child: HomeSectionTitle(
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
              return const HomeEmptyCard(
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
                        child: Text('#', style: _tableHeaderStyle),
                      ),
                      Expanded(
                        flex: 5,
                        child: Text('TEAM', style: _tableHeaderStyle),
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
                Get.toNamed('/league-table');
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
                color: index == 1 ? AppColor.primary : AppColor.grey,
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
