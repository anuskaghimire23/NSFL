import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/widgets/app_bottom_navigation.dart';

import '../controller/home_controller.dart';
import '../model/points_table_model.dart';
import '../utils/app_color.dart';


class LeagueTableView extends GetView<HomeController> {
  const LeagueTableView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Row(
                children: [
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                    ),
                  ),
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
                  Obx(
                    () => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Season ${controller.selectedSeason.value}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // OVERALL / HOME / AWAY TABS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: const _StandingsTabs(),
            ),

            const SizedBox(height: 18),

            // TABLE
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.pointsTable.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primary,
                    ),
                  );
                }

                if (controller.pointsTable.isEmpty) {
                  return const Center(
                    child: Text(
                      'No standings available',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final teams = [...controller.pointsTable];

                teams.sort((a, b) {
                  final points = b.points.compareTo(a.points);
                  if (points != 0) return points;

                  final gdB = b.goalsFor - b.goalsAgainst;
                  final gdA = a.goalsFor - a.goalsAgainst;

                  final gd = gdB.compareTo(gdA);
                  if (gd != 0) return gd;

                  return b.goalsFor.compareTo(a.goalsFor);
                });

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColor.card,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      const _TableHeader(),
                      const Divider(
                        color: Color(0xFF39333D),
                      ),
                      Expanded(
                        child: ListView.separated(
                          itemCount: teams.length,
                          separatorBuilder: (_, __) =>
                              const Divider(
                            color: Color(0xFF39333D),
                            height: 1,
                          ),
                          itemBuilder: (context, index) {
                            return _TeamRow(
                              team: teams[index],
                              rank: index + 1,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),

            const SizedBox(height: 12),

            // FORM GUIDE
            const _FormGuide(),

            const SizedBox(height: 12),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 2,
        onTap: (index) {
          if (index == 2) return;

          if (index == 0) {
            Get.back();
            return;
          }

          if (index == 1) {
            Get.toNamed('/fixtures');
            return;
          }

          if (index == 3) {
            Get.toNamed('/teams');
            return;
          }

          Get.snackbar(
            AppBottomNavigation.labels[index],
            '${AppBottomNavigation.labels[index]} section is coming soon.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF211C25),
            colorText: Colors.white,
            margin: const EdgeInsets.all(12),
          );
        },
      ),
    );
  }
}

// --------------------------------------------------
// TABS
// --------------------------------------------------

class _StandingsTabs extends StatefulWidget {
  const _StandingsTabs();

  @override
  State<_StandingsTabs> createState() => _StandingsTabsState();
}

class _StandingsTabsState extends State<_StandingsTabs> {
  int selectedIndex = 0;

  final tabs = ['Overall', 'Home', 'Away'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF17141B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: List.generate(
          tabs.length,
          (index) => Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedIndex = index;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selectedIndex == index
                      ? AppColor.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    color: selectedIndex == index
                        ? Colors.white
                        : AppColor.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// TABLE HEADER
// --------------------------------------------------

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  static const style = TextStyle(
    color: AppColor.grey,
    fontSize: 10,
    fontWeight: FontWeight.bold,
  );

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SizedBox(width: 23, child: Text('#', style: style)),
        Expanded(
          child: Text('TEAM', style: style),
        ),
        _HeaderCell('P'),
        _HeaderCell('W'),
        _HeaderCell('D'),
        _HeaderCell('L'),
        _HeaderCell('GD'),
        _HeaderCell('PTS'),
      ],
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String value;

  const _HeaderCell(this.value);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 29,
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColor.grey,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// --------------------------------------------------
// TEAM ROW
// --------------------------------------------------

class _TeamRow extends StatelessWidget {
  final PointsTableModel team;
  final int rank;

  const _TeamRow({
    required this.team,
    required this.rank,
  });

  @override
  Widget build(BuildContext context) {
    final gd = team.goalsFor - team.goalsAgainst;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 23,
            child: Text(
              '$rank',
              style: TextStyle(
                color: rank <= 3
                    ? AppColor.primary
                    : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: Row(
              children: [
                Container(
                  width: 27,
                  height: 27,
                  decoration: const BoxDecoration(
                    color: Color(0xFF39333D),
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: team.team.teamLogo.isNotEmpty
                      ? Image.network(
                          team.team.teamLogo,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(
                            Icons.shield,
                            color: Colors.white,
                            size: 17,
                          ),
                        )
                      : const Icon(
                          Icons.shield,
                          color: Colors.white,
                          size: 17,
                        ),
                ),

                const SizedBox(width: 7),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.team.teamName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      _FormDots(form: team.form),
                    ],
                  ),
                ),
              ],
            ),
          ),

          _ValueCell('${team.matchPlayed}'),
          _ValueCell('${team.matchWon}'),
          _ValueCell('${team.matchDrawn}'),
          _ValueCell('${team.matchLost}'),

          SizedBox(
            width: 29,
            child: Text(
              gd > 0 ? '+$gd' : '$gd',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gd >= 0
                    ? const Color(0xFF20C878)
                    : const Color(0xFFFF4D5D),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SizedBox(
            width: 29,
            child: Text(
              '${team.points}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColor.primary,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValueCell extends StatelessWidget {
  final String value;

  const _ValueCell(this.value);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 29,
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
        ),
      ),
    );
  }
}

// --------------------------------------------------
// RECENT FORM
// --------------------------------------------------

class _FormDots extends StatelessWidget {
  final String form;

  const _FormDots({required this.form});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: form.toUpperCase().split('').take(5).map((result) {
        final color = result == 'W'
            ? const Color(0xFF20C878)
            : result == 'L'
                ? const Color(0xFFFF4D5D)
                : const Color(0xFFFFB52E);

        return Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.only(right: 3),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        );
      }).toList(),
    );
  }
}

// --------------------------------------------------
// FORM GUIDE
// --------------------------------------------------

class _FormGuide extends StatelessWidget {
  const _FormGuide();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Form Guide',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _item(const Color(0xFF20C878), 'Win'),
              _item(const Color(0xFFFFB52E), 'Draw'),
              _item(const Color(0xFFFF4D5D), 'Loss'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _item(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Row(
        children: [
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: const TextStyle(color: AppColor.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}