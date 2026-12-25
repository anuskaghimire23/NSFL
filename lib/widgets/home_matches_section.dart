
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/home_controller.dart';
import '../../model/point_status_model.dart';
import '../../utils/app_color.dart';
import 'home_common_widgets.dart';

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
          const HomeSectionTitle(title: 'Upcoming Matches'),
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
                    TextButton(
                      onPressed: () {},
                      child: const Text(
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
          HomeSectionTitle(
            title: 'Top Scorers',
            action: 'See all',
            onAction: () {
              Get.toNamed('/scorer');
            },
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
              return const HomeEmptyCard(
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
                      final matchingTeams =
                          controller.pointsTable.where(
                        (item) => item.team.id == teamId,
                      );

                      if (matchingTeams.isNotEmpty) {
                        teamName =
                            matchingTeams.first.team.teamName;
                        teamLogo =
                            matchingTeams.first.team.teamLogo;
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
