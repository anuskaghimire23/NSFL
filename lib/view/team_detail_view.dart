import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/controller/team_detail_controller.dart';
import 'package:nsfl/model/team_model.dart';
import 'package:nsfl/widgets/team_ui.dart';

class TeamDetailView extends GetView<TeamDetailController> {
  const TeamDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return TeamPage(
      child: Obx(() {
        final team = controller.team.value;

        if (team == null) {
          return Column(
            children: [
              const BackHeader(title: 'TEAM'),
              Expanded(
                child: StateMessage(
                  loading: controller.isLoading.value,
                  message: controller.error.value,
                  onRetry: controller.getTeam,
                ),
              ),
            ],
          );
        }

        final tab = controller.tab.value;
        final filter = controller.filter.value;

        return Column(
          children: [
            BackHeader(title: (team.teamName ?? '-').toUpperCase()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                children: [
                  _infoCard(team),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      for (final name in ['Squad', 'Matches'])
                        TabTitle(
                          label: name,
                          selected: tab == name,
                          onTap: () => controller.tab.value = name,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (tab == 'Matches')
                    Padding(
                      padding: const EdgeInsets.all(30),
                      child: Text(
                        'Team matches are coming soon.',
                        textAlign: TextAlign.center,
                        style: TeamUi.body(14, TeamUi.grey),
                      ),
                    )
                  else ...[
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final option in controller.filters)
                            Pill(
                              label: option,
                              selected: filter == option,
                              onTap: () => controller.filter.value = option,
                            ),
                        ],
                      ),
                    ),
                    for (final group in controller.groups.entries)
                      if ((filter == 'All' || filter == group.key) &&
                          controller.playersIn(group.key).isNotEmpty) ...[
                        _title(group.value),
                        _box([
                          for (final player
                              in controller.playersIn(group.key))
                            _playerRow(player),
                        ]),
                      ],
                    if (controller.staff.isNotEmpty) ...[
                      _title('TEAM STAFF'),
                      _box([
                        for (final member in controller.staff)
                          _staffRow(member.name, member.role, member.image),
                      ]),
                    ],
                  ],
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _infoCard(Doc team) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TeamUi.card,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(
                name: team.teamName,
                url: team.teamLogo?.url,
                size: 80,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _meta(Icons.location_on_outlined,
                        'LOCATION: ${(team.stadium ?? '-').toUpperCase()}'),
                    _meta(Icons.calendar_today_outlined,
                        'ESTABLISHED: ${team.foundedYear ?? '-'}'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: TeamUi.pink.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${controller.squad.length} Players',
                            style: TeamUi.body(
                                13, TeamUi.pink, FontWeight.w700),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => TeamUi.comingSoon('Follow'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: TeamUi.pink,
                            side: const BorderSide(color: TeamUi.pink),
                          ),
                          icon: const Icon(
                              Icons.notifications_none_rounded,
                              size: 17),
                          label: const Text('Follow'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if ((team.teamDetails ?? '').isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              team.teamDetails!,
              style: TeamUi.body(14, const Color(0xFFC9C3CE))
                  .copyWith(height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: TeamUi.pink),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TeamUi.body(14, Colors.white, FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Text(text, style: TeamUi.heading(20)),
    );
  }

  Widget _box(List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: TeamUi.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: TeamUi.border),
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _playerRow(Player player) {
    return InkWell(
      onTap: () {
        if (player.id != null) {
          Get.toNamed('/player', arguments: player.id);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Text(
                '${player.jersey ?? '-'}',
                style: TeamUi.heading(26, TeamUi.pink),
              ),
            ),
            Avatar(
              name: player.name,
              url: player.img?.url,
              person: true,
              size: 44,
              color: const Color(0xFF26222B),
              border: false,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                player.name ?? '-',
                style: TeamUi.body(16, Colors.white, FontWeight.w600),
              ),
            ),
            const Icon(Icons.chevron_right, color: TeamUi.grey),
          ],
        ),
      ),
    );
  }

  Widget _staffRow(String name, String role, String? image) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Avatar(
            name: name,
            url: image,
            person: true,
            size: 54,
            color: const Color(0xFF26222B),
            border: false,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TeamUi.body(16, Colors.white, FontWeight.w600),
                ),
                Text(
                  role,
                  style: TeamUi.body(11, TeamUi.grey, FontWeight.w700),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: TeamUi.grey),
        ],
      ),
    );
  }
}