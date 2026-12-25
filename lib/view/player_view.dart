import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/controller/player_controller.dart';
import 'package:nsfl/model/player_model.dart';
import 'package:nsfl/widgets/team_ui.dart';

class PlayerView extends GetView<PlayerController> {
  const PlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    return TeamPage(
      child: Column(
        children: [
          const BackHeader(title: 'PLAYER'),
          Expanded(
            child: Obx(() {
              final player = controller.player.value;

              if (player == null) {
                return StateMessage(
                  loading: controller.isLoading.value,
                  message: controller.error.value,
                  onRetry: controller.getPlayer,
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                children: [
                  _header(player),
                  _title('NSFL STATS'),
                  Row(
                    children: [
                      _stat('Appearances', player.appearance,
                          const Color(0xFF60A5FA)),
                      const SizedBox(width: 14),
                      _stat('Goals', player.goals, const Color(0xFF22C55E)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _stat('Cleansheets', player.cleansheet,
                          const Color(0xFFC084FC)),
                      const SizedBox(width: 14),
                      _stat('Yellow Cards', player.yellowcards,
                          const Color(0xFFFBBF24)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _stat('Red Cards', player.redcards,
                          const Color(0xFFF87171)),
                    ],
                  ),
                  _title('PERSONAL INFO'),
                  _personalInfo(player),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  // DateTime from the API may be in UTC
  DateTime? _birthDate(Doc player) => player.dateofbirth?.toLocal();

  String _age(Doc player) {
    final dob = _birthDate(player);
    if (dob == null) return '-';

    final now = DateTime.now();
    var age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return '$age YRS';
  }

  Widget _header(Doc player) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.fromARGB(255, 240, 72, 156), Color(0xFF1E2A45)],
        ),
      ),
      child: Row(
        children: [
          Avatar(
            name: player.name,
            url: player.img?.url,
            person: true,
            size: 108,
            color: Colors.white,
            textColor: Colors.black,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Avatar(
                      name: player.team?.teamName,
                      url: player.team?.teamLogo?.url,
                      size: 22,
                      border: false,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        (player.team?.teamName ?? '-').toUpperCase(),
                        style: TeamUi.body(13, Colors.white, FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  (player.name ?? '-').toUpperCase(),
                  style: TeamUi.heading(28).copyWith(height: 1.1),
                ),
                const SizedBox(height: 6),
                Text('JERSEY NO: ${player.jersey ?? '-'}',
                    style: TeamUi.body(14)),
                Text('POSITION: ${(player.position ?? '-').toUpperCase()}',
                    style: TeamUi.body(14)),
                Text('AGE: ${_age(player)}', style: TeamUi.body(14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 14),
      child: Text(text, style: TeamUi.heading(22)),
    );
  }

  Widget _stat(String label, num? value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withOpacity(0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TeamUi.body(14, color, FontWeight.w600)),
            const SizedBox(height: 6),
            Text('${value ?? 0}', style: TeamUi.heading(40)),
          ],
        ),
      ),
    );
  }

  Widget _personalInfo(Doc player) {
    final dob = _birthDate(player);
    String two(int n) => n.toString().padLeft(2, '0');

    final height = player.height;
    final weight = player.weight?.value;

    final rows = {
      'DATE OF BIRTH':
          dob == null ? '-' : '${two(dob.day)}-${two(dob.month)}-${dob.year}',
      'NATIONALITY': (player.nationality ?? '-').toUpperCase(),
      'HEIGHT': height?.feet == null
          ? '-'
          : '${height!.feet} FT ${height.inches ?? 0} IN',
      'WEIGHT': weight == null ? '-' : '$weight KG',
    }.entries.toList();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: TeamUi.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: TeamUi.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Text(rows[i].key,
                      style: TeamUi.body(12, TeamUi.grey, FontWeight.w700)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rows[i].value,
                      textAlign: TextAlign.right,
                      style: TeamUi.body(16, Colors.white, FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}