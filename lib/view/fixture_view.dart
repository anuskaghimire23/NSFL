import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/controller/fixture_controller.dart';

import 'package:nsfl/model/match_model.dart';
import 'package:nsfl/routes/app_routes.dart';
import 'package:nsfl/service/match_service.dart';
import 'package:nsfl/widgets/app_bottom_navigation.dart';
import 'package:nsfl/widgets/team_ui.dart';

class FixturesView extends GetView<FixturesController> {
  
  const FixturesView({super.key});

  static const _colors = [
    Color(0xFF1E3A8A),
    Color(0xFF7F1D1D),
    Color(0xFFB45309),
    Color(0xFF2563EB),
  ];

  void _onNavTap(int index) {
    if (index == 0) {
      Get.until((route) => route.isFirst);
    } else if (index == 2) {
      Get.toNamed(AppRoutes.leagueTable);
    } else if (index == 3) {
      Get.toNamed(AppRoutes.teams);
    } else if (index == 4) {
      TeamUi.comingSoon('More');
    }
  }

  @override
  Widget build(BuildContext context) {
   Get.put(FixturesController(FixturesService()));
    return Scaffold(
      backgroundColor: const Color(0xFF100D13),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Text('FIXTURES', style: TeamUi.heading(34)),
                  const Spacer(),
                  Obx(
                    () => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: TeamUi.pink,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Season ${controller.season}',
                        style: TeamUi.body(13, Colors.black, FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Obx(_filters),
            const SizedBox(height: 12),
            Expanded(child: Obx(_list)),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(selectedIndex: 1, onTap: _onNavTap),
    );
  }

  Widget _row(List<Widget> children) {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 18),
        children: children,
      ),
    );
  }

  Widget _filters() {
    final tab = controller.tab.value;
    final week = controller.week.value;
    final team = controller.team.value;

    Widget tabPill(String label, FixtureTab value) => Pill(
          label: label,
          selected: tab == value,
          onTap: () => controller.tab.value = value,
        );

    return Column(
      children: [
        _row([
          tabPill('All Matches', FixtureTab.all),
          tabPill('Today’s', FixtureTab.today),
          tabPill('Upcoming', FixtureTab.upcoming),
        ]),
        _row([
          for (final value in controller.weeks)
            Pill(
              label: 'Wk $value',
              selected: week == value,
              onTap: () => controller.toggleWeek(value),
            ),
        ]),
        _row([
          Pill(
            label: 'All Teams',
            selected: team == null,
            onTap: () => controller.team.value = null,
          ),
          for (final name in controller.teams)
            Pill(
              label: name,
              selected: team == name,
              onTap: () => controller.team.value = name,
            ),
        ]),
      ],
    );
  }

  Widget _list() {
    final sections = controller.sections;

    if (controller.matches.isEmpty) {
      return StateMessage(
        loading: controller.isLoading.value,
        message: controller.error.value.isEmpty
            ? 'No matches available'
            : controller.error.value,
        onRetry: controller.getMatches,
      );
    }

    return RefreshIndicator(
      color: TeamUi.pink,
      onRefresh: controller.getMatches,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        children: [
          if (sections.isEmpty)
            Center(child: Text('No matches here', style: TeamUi.body(15))),
          for (final section in sections.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 10),
              child: Text(
                section.key,
                style: TeamUi.heading(
                  16,
                  section.key == 'GRAND FINALE' ? TeamUi.pink : TeamUi.grey,
                ),
              ),
            ),
            for (final match in section.value) _card(match),
          ],
        ],
      ),
    );
  }

  Widget _card(MatchModel match) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TeamUi.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: match.isFinal ? TeamUi.pink : TeamUi.border),
      ),
      child: Column(
        children: [
          _team(match.home, match.homeLogo, match.homeScore, match.homeWon),
          const SizedBox(height: 14),
          _team(match.away, match.awayLogo, match.awayScore, match.awayWon),
        ],
      ),
    );
  }

  Widget _team(String name, String logo, int? score, bool won) {
    final color = won ? Colors.white : TeamUi.grey;

    return Row(
      children: [
        Avatar(
          name: name,
          url: logo,
          size: 32,
          border: false,
          color: _colors[name.length % _colors.length],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            name,
            style: TeamUi.body(15, color, won ? FontWeight.w700 : FontWeight.w500),
          ),
        ),
        Text('${score ?? '-'}', style: TeamUi.heading(24, color)),
      ],
    );
  }
}