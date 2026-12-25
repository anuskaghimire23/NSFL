// lib/view/results_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/controller/result_controller.dart';

import 'package:nsfl/model/match_model.dart';
import 'package:nsfl/routes/app_routes.dart';
import 'package:nsfl/widgets/app_bottom_navigation.dart';
import 'package:nsfl/widgets/team_ui.dart';

class ResultsView extends GetView<ResultsController> {
  const ResultsView({super.key});

  void _onNavTap(int index) {
    if (index == 0) {
      Get.until((route) => route.isFirst);
    } else if (index == 1) {
      Get.toNamed(AppRoutes.fixtures);
    } else if (index == 2) {
      Get.toNamed(AppRoutes.leagueTable);
    } else if (index == 3) {
      Get.toNamed(AppRoutes.teams);
    } else {
      TeamUi.comingSoon(AppBottomNavigation.labels[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C11),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [Color(0xFF260F1D), Color(0xFF0F0C11)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _header(),
              Obx(_teamFilter),
              _venue(),
              Expanded(child: Obx(_list)),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          AppBottomNavigation(selectedIndex: 1, onTap: _onNavTap),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Text('RESULTS', style: TeamUi.heading(34)),
          const Spacer(),
          Obx(() {
            final season = controller.season.value;
            final years = controller.seasons;
            if (season == null) return const SizedBox.shrink();

            return PopupMenuButton<int>(
              onSelected: controller.selectSeason,
              itemBuilder: (_) => [
                for (final y in years)
                  PopupMenuItem(value: y, child: Text('Season $y')),
              ],
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: TeamUi.pink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 15, color: Colors.black),
                    const SizedBox(width: 8),
                    Text('Season $season',
                        style:
                            TeamUi.body(13, Colors.black, FontWeight.w700)),
                    const Icon(Icons.keyboard_arrow_down,
                        size: 20, color: Colors.black),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _teamFilter() {
    final selected = controller.team.value;

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        children: [
          // Filter icon from the design. No action yet.
          const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xFF3A1528),
            child: Icon(Icons.tune, color: TeamUi.pink),
          ),
          const SizedBox(width: 10),
          _chip('All Teams', null, selected),
          for (final name in controller.teams) _chip(name, name, selected),
        ],
      ),
    );
  }

  Widget _chip(String label, String? value, String? selected) {
    final active = value == selected;

    return GestureDetector(
      onTap: () => controller.team.value = value,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? TeamUi.pink : TeamUi.card,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: active ? TeamUi.pink : TeamUi.border),
        ),
        child: Row(
          children: [
            if (value != null) ...[
              _badge(value, 24),
              const SizedBox(width: 8),
            ],
            Text(label,
                style: TeamUi.body(14,
                    active ? Colors.black : Colors.white, FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _venue() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined, size: 18, color: TeamUi.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text('All matches played at Dhapakhel, Lalitpur',
                style: TeamUi.body(14, TeamUi.grey)),
          ),
        ],
      ),
    );
  }

  Widget _list() {
    final sections = controller.sections;

    if (controller.matches.isEmpty) {
      return StateMessage(
        loading: controller.isLoading.value,
        message: controller.error.value.isEmpty
            ? 'No results yet'
            : controller.error.value,
        onRetry: controller.getResults,
      );
    }

    return RefreshIndicator(
      color: TeamUi.pink,
      onRefresh: controller.getResults,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        children: [
          if (sections.isEmpty)
            Center(child: Text('No results here', style: TeamUi.body(15))),
          for (final section in sections.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 10),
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
    // In a draw neither team is dimmed.
    final draw = match.homeScore == match.awayScore;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TeamUi.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: match.isFinal ? TeamUi.pink : TeamUi.border,
          width: match.isFinal ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          _team(match.home, match.homeScore, match.homeWon || draw),
          const SizedBox(height: 14),
          _team(match.away, match.awayScore, match.awayWon || draw),
        ],
      ),
    );
  }

  Widget _team(String name, int? score, bool bright) {
    final color = bright ? Colors.white : TeamUi.grey;

    return Row(
      children: [
        _badge(name, 32),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            name,
            style: TeamUi.body(
                15, color, bright ? FontWeight.w700 : FontWeight.w500),
          ),
        ),
        Text('${score ?? '-'}', style: TeamUi.heading(24, color)),
      ],
    );
  }

  Widget _badge(String name, double size) {
    const colors = {
      'daffey': Color(0xFFB45309),
      'thunderbolts': Color(0xFF1E3A8A),
      'rhinos': Color(0xFFEA580C),
      'sagarmatha': Color(0xFF15803D),
      'eagles': Color(0xFF4338CA),
      'dragons': Color(0xFF7F1D1D),
      'pandas': Color(0xFFDC2626),
      'kanjirowa': Color(0xFF2563EB),
    };

    final lower = name.toLowerCase();
    final color = colors.entries
        .firstWhere(
          (e) => lower.contains(e.key),
          orElse: () => const MapEntry('', Color(0xFF4B5563)),
        )
        .value;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        // The design shows SG for Sagarmatha.
        lower.contains('sagarmatha') ? 'SG' : TeamUi.initials(name),
        style: TeamUi.heading(size * 0.4),
      ),
    );
  }
}