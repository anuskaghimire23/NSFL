
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/widgets/app_bottom_navigation.dart';
import 'package:nsfl/widgets/faetured_matched_card_widgets.dart';
import 'package:nsfl/widgets/home_common_widgets.dart';
import 'package:nsfl/widgets/home_match_widgets.dart';
import 'package:nsfl/widgets/home_matches_section.dart';
import 'package:nsfl/widgets/home_sponsors_highlights_section.dart';
import 'package:nsfl/widgets/home_standings_section.dart';
import 'package:nsfl/widgets/home_stats_section.dart';
import 'package:nsfl/widgets/homeheader_widgets.dart';

import '../controller/home_controller.dart';
import '../utils/app_color.dart';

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
                      FinalMatchCard(
                        controller: controller,
                      ),

                      const SizedBox(height: 20),

                      // QUICK NAVIGATION
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        child: Row(
                          children: [
                            QuickActionCard(
                              icon: Icons.calendar_month_rounded,
                              title: 'Fixtures',
                              onTap: () {
                                Get.toNamed('fixtures');
                              },
                            ),
                            const SizedBox(width: 12),
                            QuickActionCard(
                              icon: Icons.track_changes_rounded,
                              title: 'Results',
                              onTap: () {
                                showComingSoon('Results');
                              },
                            ),
                            const SizedBox(width: 12),
                            QuickActionCard(
                              icon: Icons.emoji_events_rounded,
                              title: 'Table',
                              onTap: () {
                                Get.toNamed('/league-table');
                              },
                            ),
                            const SizedBox(width: 12),
                            QuickActionCard(
                              icon: Icons.groups_rounded,
                              title: 'Teams',
                              onTap: () {
                                Get.toNamed('/teams');
                              },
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

      // SHARED BOTTOM NAVIGATION
      // bottomNavigationBar: AppBottomNavigation(
      //   selectedIndex: selectedIndex,
      //   onTap: (index) {
      //     if (index == 2) {
      //       Get.toNamed('/league-table');
      //       return;
      //     }

      //     setState(() {
      //       selectedIndex = index;
      //     });

      //     if (index != 0) {
      //       showComingSoon(
      //         AppBottomNavigation.labels[index],
      //       );
      //     }
      //   },
      // ),
      // SHARED BOTTOM NAVIGATION
bottomNavigationBar: AppBottomNavigation(
  selectedIndex: selectedIndex,
  onTap: (index) {
    // Table
    if (index == 2) {
      Get.toNamed('/league-table');
      return;
    }

    // Teams
    if (index == 3) {
      Get.toNamed('/teams');
      return;
    }

    setState(() {
      selectedIndex = index;
    });

    if (index != 0) {
      showComingSoon(
        AppBottomNavigation.labels[index],
      );
    }
  },
),
    );
  }
}
