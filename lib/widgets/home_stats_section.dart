
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/home_controller.dart';
import '../../utils/app_color.dart';
import 'home_common_widgets.dart';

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
        final totalMatches =
            controller.pointsTable.fold<int>(
              0,
              (sum, item) => sum + item.matchPlayed,
            ) ~/
            2;

        final totalGoals =
            controller.pointsTable.fold<int>(
              0,
              (sum, item) => sum + item.goalsFor,
            ) ~/
            2;

        final average = totalMatches == 0
            ? '0.00'
            : (totalGoals / totalMatches).toStringAsFixed(2);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeSectionTitle(
              title: 'Season Stats',
              action: 'See all',
              onAction: () {
                Get.toNamed('/season-stats');
              },
            ),
            const SizedBox(height: 17),
            Row(
              children: [
                Expanded(
                  child: HomeStatCard(
                    value: '$totalMatches',
                    label: 'MATCHES',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HomeStatCard(
                    value: '$totalGoals',
                    label: 'GOALS',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HomeStatCard(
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
