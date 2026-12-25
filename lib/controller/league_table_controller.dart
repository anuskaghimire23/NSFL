
import 'package:get/get.dart';
import 'package:nsfl/model/points_table_model.dart';
import 'package:nsfl/service/home_service.dart';


class LeagueTableController extends GetxController {
  final isLoading = false.obs;

  final overallStandings = <PointsTableModel>[].obs;
  final homeStandings = <PointsTableModel>[].obs;
  final awayStandings = <PointsTableModel>[].obs;

  final selectedTab = 0.obs;

  List<PointsTableModel> get currentStandings {
    switch (selectedTab.value) {
      case 1:
        return homeStandings;
      case 2:
        return awayStandings;
      default:
        return overallStandings;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchStandings();
  }

  int? _parseScore(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  int _parseId(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Future<void> fetchStandings() async {
    isLoading.value = true;

    try {
      // 1. Fetch official overall standings
      final pointsResponse = await HomeService.getPointsTable();

      final List pointsData = pointsResponse.data['data'] ?? [];

      overallStandings.assignAll(
        pointsData
            .map((e) => PointsTableModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList(),
      );

      // 2. Fetch all matches
      final matchesResponse = await HomeService.getMatches();

      final List matches = matchesResponse.data['docs'] ?? [];

      // Create a statistics object for every team.
      final Map<int, _TeamStats> homeStats = {};
      final Map<int, _TeamStats> awayStats = {};

      for (final team in overallStandings) {
        homeStats[team.teamId] = _TeamStats(team);
        awayStats[team.teamId] = _TeamStats(team);
      }

      // 3. Calculate Home and Away statistics
      for (final item in matches) {
        final match = Map<String, dynamic>.from(item);

        final status =
            (match['status'] ?? '').toString().toLowerCase();

        // Do not count unfinished matches.
        if (status != 'completed') continue;

        final homeScore = _parseScore(match['scoreHome']);
        final awayScore = _parseScore(match['scoreAway']);

        // Ignore matches with missing scores.
        if (homeScore == null || awayScore == null) continue;

        final homeTeam = match['homeTeam'];
        final awayTeam = match['awayTeam'];

        if (homeTeam == null || awayTeam == null) continue;

        final homeId = _parseId(homeTeam['id']);
        final awayId = _parseId(awayTeam['id']);

        final date = DateTime.tryParse(
          match['match_date']?.toString() ?? '',
        ) ?? DateTime(2000);

        // Home team: home score is goals for.
        if (homeStats.containsKey(homeId)) {
          homeStats[homeId]!.addResult(
            homeScore,
            awayScore,
            date,
          );
        }

        // Away team: away score is goals for.
        if (awayStats.containsKey(awayId)) {
          awayStats[awayId]!.addResult(
            awayScore,
            homeScore,
            date,
          );
        }
      }

      // 4. Convert calculated statistics to table models.
      homeStandings.assignAll(
        homeStats.values.map((e) => e.toModel()).toList()
          ..sort(_compareStandings),
      );

      awayStandings.assignAll(
        awayStats.values.map((e) => e.toModel()).toList()
          ..sort(_compareStandings),
      );

      // Keep official overall standings in backend order.
    } catch (e, stackTrace) {
      print('League standings error: $e');
      print(stackTrace);
    } finally {
      isLoading.value = false;
    }
  }

  int _compareStandings(
    PointsTableModel a,
    PointsTableModel b,
  ) {
    if (a.points != b.points) {
      return b.points.compareTo(a.points);
    }

    final gdA = a.goalsFor - a.goalsAgainst;
    final gdB = b.goalsFor - b.goalsAgainst;

    if (gdA != gdB) {
      return gdB.compareTo(gdA);
    }

    return b.goalsFor.compareTo(a.goalsFor);
  }
}

class _TeamStats {
  final PointsTableModel original;

  int played = 0;
  int won = 0;
  int drawn = 0;
  int lost = 0;
  int goalsFor = 0;
  int goalsAgainst = 0;

  final List<MapEntry<DateTime, String>> _form = [];

  _TeamStats(this.original);

  void addResult(
    int scored,
    int conceded,
    DateTime date,
  ) {
    played++;

    goalsFor += scored;
    goalsAgainst += conceded;

    String result;

    if (scored > conceded) {
      won++;
      result = 'W';
    } else if (scored == conceded) {
      drawn++;
      result = 'D';
    } else {
      lost++;
      result = 'L';
    }

    _form.add(MapEntry(date, result));
  }

  PointsTableModel toModel() {
    _form.sort((a, b) => a.key.compareTo(b.key));

    final recentForm = _form
        .reversed
        .take(5)
        .map((e) => e.value)
        .join();

    return PointsTableModel(
      id: original.id,
      seasonId: original.seasonId,
      teamId: original.teamId,
      matchPlayed: played,
      matchWon: won,
      matchLost: lost,
      matchDrawn: drawn,
      goalsFor: goalsFor,
      goalsAgainst: goalsAgainst,
      points: (won * 3) + drawn,
      form: recentForm,
      team: original.team,
    );
  }
}
