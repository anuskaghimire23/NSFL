
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/controller/league_table_controller.dart';
import 'package:nsfl/model/points_table_model.dart';

const Color _background = Color(0xff110b11);
const Color _card = Color(0xff1b1b20);
const Color _pink = Color(0xffff2695);
const Color _muted = Color(0xff929097);

class LeagueTablePreviewCard extends GetView<LeagueTableController> {
  const LeagueTablePreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'LEAGUE TABLE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const FullLeagueTableView());
                },
                child: const Text(
                  'View Full Table',
                  style: TextStyle(
                    color: _pink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _TableHeader(),

          Obx(() {
            if (controller.isLoading.value &&
                controller.overallStandings.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: CircularProgressIndicator(color: _pink),
              );
            }

            if (controller.overallStandings.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'No league standings available',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            final teams = controller.overallStandings.take(5).toList();

            return Column(
              children: List.generate(
                teams.length,
                (index) => _StandingRow(
                  position: index + 1,
                  team: teams[index],
                ),
              ),
            );
          }),

          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Get.to(() => const FullLeagueTableView());
              },
              child: const Text(
                'VIEW FULL TABLE  →',
                style: TextStyle(
                  color: _pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FullLeagueTableView extends GetView<LeagueTableController> {
  const FullLeagueTableView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'LEAGUE TABLE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _pink,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.calendar_month,
                          color: Colors.black,
                          size: 17,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Season 2026',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.black,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Overall / Home / Away tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Obx(
                () => Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _tabButton('Overall', 0),
                      _tabButton('Home', 1),
                      _tabButton('Away', 2),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.overallStandings.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: _pink),
                  );
                }

                final teams = controller.currentStandings;

                if (teams.isEmpty) {
                  return const Center(
                    child: Text(
                      'No standings available',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: _pink,
                  onRefresh: controller.fetchStandings,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        _TableHeader(),
                        Expanded(
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: teams.length,
                            itemBuilder: (context, index) {
                              return _StandingRow(
                                position: index + 1,
                                team: teams[index],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final selected = controller.selectedTab.value == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectedTab.value = index,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _pink : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.black : _muted,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 15,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xff303036)),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 22,
            child: Text(
              '#',
              style: TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Expanded(
            flex: 5,
            child: Text(
              'TEAM',
              style: TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _headerCell('P'),
          _headerCell('W'),
          _headerCell('D'),
          _headerCell('L'),
          const SizedBox(
            width: 42,
            child: Text(
              'GD',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(
            width: 35,
            child: Text(
              'PTS',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCell(String value) {
    return SizedBox(
      width: 27,
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: _muted,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _StandingRow extends StatelessWidget {
  final int position;
  final PointsTableModel team;

  const _StandingRow({
    required this.position,
    required this.team,
  });

  Color _formColor(String result) {
    switch (result) {
      case 'W':
        return const Color(0xff20c76b);
      case 'L':
        return const Color(0xffef414d);
      case 'D':
        return const Color(0xffffb52e);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final goalDifference = team.goalsFor - team.goalsAgainst;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xff303036)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$position',
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),
          ),

          Expanded(
            flex: 5,
            child: Row(
              children: [
                Container(
                  height: 29,
                  width: 29,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xff292932),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: team.team.teamLogo.isNotEmpty
                      ? Image.network(
                          team.team.teamLogo,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const Icon(
                                Icons.shield,
                                color: Colors.white,
                                size: 19,
                              ),
                        )
                      : const Icon(
                          Icons.shield,
                          color: Colors.white,
                          size: 19,
                        ),
                ),

                const SizedBox(width: 7),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.team.teamName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'GF ${team.goalsFor} · GA ${team.goalsAgainst}',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 9,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: team.form.split('').take(5).map((result) {
                          return Container(
                            width: 9,
                            height: 9,
                            margin: const EdgeInsets.only(right: 3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _formColor(result),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          _numberCell(team.matchPlayed),
          _numberCell(team.matchWon),
          _numberCell(team.matchDrawn),
          _numberCell(team.matchLost),

          SizedBox(
            width: 42,
            child: Text(
              goalDifference > 0
                  ? '+$goalDifference'
                  : '$goalDifference',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: goalDifference >= 0
                    ? const Color(0xff20c76b)
                    : const Color(0xffef414d),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),

          SizedBox(
            width: 35,
            child: Text(
              '${team.points}',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: _pink,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _numberCell(int value) {
    return SizedBox(
      width: 27,
      child: Text(
        '$value',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
        ),
      ),
    );
  }
}
