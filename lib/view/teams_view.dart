import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/controller/teams_controller.dart';
import 'package:nsfl/model/team_model.dart';
import 'package:nsfl/utils/file_url.dart';
import 'package:nsfl/widgets/team_ui.dart';

class TeamsView extends GetView<TeamsController> {
  const TeamsView({super.key});

  static const _colors = [
    Color(0xFF1E3A8A),
    Color(0xFF7F1D1D),
    Color(0xFFB45309),
    Color(0xFF2563EB),
  ];

  @override
  Widget build(BuildContext context) {
    return TeamPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Row(
              children: [
                Text('TEAMS', style: TeamUi.heading(34)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 225, 88, 156),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 15, color: Colors.black),
                      const SizedBox(width: 7),
                      Text(
                        'Season 2026',
                        style:
                            TeamUi.body(13, Colors.black, FontWeight.w700),
                      ),
                      const Icon(Icons.keyboard_arrow_down,
                          size: 18, color: Colors.black),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // TABS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                TabTitle(label: 'Explore Teams', selected: true, onTap: () {}),
                TabTitle(
                  label: 'Team of the Season',
                  selected: false,
                  onTap: () => TeamUi.comingSoon('Team of the Season'),
                ),
              ],
            ),
          ),

          // SEARCH
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: TextField(
              onChanged: (value) => controller.search.value = value,
              style: TeamUi.body(15),
              decoration: InputDecoration(
                hintText: 'Search teams',
                hintStyle: TeamUi.body(15, TeamUi.grey),
                prefixIcon: const Icon(Icons.search, color: TeamUi.grey),
                filled: true,
                fillColor: TeamUi.card,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: TeamUi.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color.fromARGB(255, 93, 91, 91)),
                ),
              ),
            ),
          ),

          // SORT FILTERS
          SizedBox(
            height: 40,
            child: Obx(() {
              final selected = controller.sortBy.value;

              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 18),
                children: [
                  for (final option in controller.sortOptions)
                    Pill(
                      label: option,
                      selected: selected == option,
                      onTap: () => controller.sortBy.value = option,
                    ),
                ],
              );
            }),
          ),

          const SizedBox(height: 16),

          // GRID
          Expanded(
            child: Obx(() {
              final teams = controller.visibleTeams;

              if (controller.teams.isEmpty) {
                return StateMessage(
                  loading: controller.isLoading.value,
                  message: controller.error.value.isEmpty
                      ? 'No teams available'
                      : controller.error.value,
                  onRetry: controller.getTeams,
                );
              }

              return RefreshIndicator(
                color: TeamUi.pink,
                onRefresh: controller.getTeams,
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                  itemCount: teams.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 274,
                  ),
                  itemBuilder: (_, index) => _teamCard(teams[index]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _teamCard(Doc team) {
    return GestureDetector(
      onTap: () {
        if (team.id != null) {
          Get.toNamed('/team-detail', arguments: team.id);
        }
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: TeamUi.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: TeamUi.border),
        ),
        child: Column(
          children: [
            Container(
              height: 166,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color.fromARGB(255, 218, 80, 149), Color.fromARGB(255, 155, 31, 91)],
                ),
              ),
              child: Column(
                children: [
                  Avatar(
                    name: team.teamName,
                    url: fileUrl(team.teamLogo?.url),
                    color: _colors[(team.id ?? 0) % _colors.length],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    (team.teamName ?? '-').toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TeamUi.heading(17).copyWith(height: 1.15),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _info(Icons.calendar_today_outlined,
                        'EST. ${team.foundedYear ?? '-'}'),
                    _info(Icons.location_on_outlined,
                        (team.stadium ?? '-').toUpperCase()),
                    _info(Icons.person_outline, team.teamManager ?? '-'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: TeamUi.pink),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TeamUi.body(13),
            ),
          ),
        ],
      ),
    );
  }
}
