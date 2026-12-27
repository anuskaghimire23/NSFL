import 'package:get/get.dart';
import 'package:nsfl/controller/home_controller.dart'; // CHECK this path
import 'package:nsfl/model/season_stats_models.dart';
import 'package:nsfl/service/home_service.dart';


class SeasonStatsController extends GetxController {
  /// Reuses the Home data, or loads it if Home has not been created yet.
  final HomeController home = Get.isRegistered<HomeController>()
      ? Get.find<HomeController>()
      : Get.put(HomeController(), permanent: true);

  final _playerRows = <Map>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadScorers();
  }

  Future<void> _loadScorers() async {
    try {
            final data = await HomeService.getAllPlayersWithStats();
      _playerRows.assignAll(data.whereType<Map>());
    } catch (e) {
      Get.log('Season stats scorers: $e', isError: true);
    }
  }

  Future<void> reload() async {
    await Future.wait([home.getHomeData(), _loadScorers()]);
  }

  bool get isLoading => home.isLoading.value;

  /// Null until matches arrive. Read inside Obx so it updates.
  SeasonStats? get stats {
    final raw = home.matches
        .whereType<Map>()
        .where((m) => m['homeTeam'] is Map && m['awayTeam'] is Map)
        .toList();
    final table = home.pointsTable.toList();
    final playerTeams = Map<int, int>.from(home.playerTeamIdMap);
    final scorers = _playerRows.map((p) => ScorerModel.fromMap(p, playerTeams)).toList();
    if (raw.isEmpty) return null;

    final teams = <String, StatsTeam>{
      for (final item in table)
        '${item.teamId}': StatsTeam(
          id: '${item.teamId}',
          name: item.team.teamName,
          logo: item.team.teamLogo,
        ),
    };
    for (final m in raw) {
      for (final t in [m['homeTeam'] as Map, m['awayTeam'] as Map]) {
        final id = '${toInt(t['id'])}';
        teams.putIfAbsent(id, () => StatsTeam(id: id, name: '${t['team_name'] ?? '-'}'));
      }
    }

    // Grand Finale = the only match in the latest week (your Home rule).
    final lastWeek = raw.map((m) => toInt(m['week'])).reduce((a, b) => a > b ? a : b);
    final oneInLastWeek = raw.where((m) => toInt(m['week']) == lastWeek).length == 1;

    return SeasonStats.from(
      teams: teams.values.toList(),
      matches: [
        for (final m in raw)
          MatchModel.fromMap(m, isFinal: oneInLastWeek && toInt(m['week']) == lastWeek),
      ],
      scorers: scorers,
    );
  }
}

class SeasonStatsBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SeasonStatsController());
}