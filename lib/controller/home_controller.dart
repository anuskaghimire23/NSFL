
import 'package:get/get.dart';
import 'package:nsfl/model/point_status_model.dart';
import 'package:nsfl/model/points_table_model.dart';
import 'package:nsfl/model/sponsor_model.dart';
import 'package:nsfl/service/home_service.dart';

class LeagueStanding {
  final int teamId;
  final String teamName;
  final String teamLogo;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;
  final int points;
  final String form;

  LeagueStanding({
    required this.teamId,
    required this.teamName,
    required this.teamLogo,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.points,
    required this.form,
  });

  int get goalDifference => goalsFor - goalsAgainst;
}

class HomeController extends GetxController {
  var isLoading = false.obs;

  RxString selectedSeason = '2026'.obs;

  var headlines = <dynamic>[].obs;
  var upcomingMatch = Rxn<dynamic>();
  var currentMatch = Rxn<dynamic>();

  var pointsTable = <PointsTableModel>[].obs;

  var players = <Datum>[].obs;

  var playerTeamIdMap = <int, int>{}.obs;
  var playerPositionMap = <int, String>{}.obs;

  var sponsors = <Doc>[].obs;

  // All matches downloaded from backend
  var matches = <dynamic>[].obs;

  // League table tab
  var selectedTableTab = 'Overall'.obs;

  // Calculated standings
  var leagueStandings = <LeagueStanding>[].obs;

  // ------------------------------------------------
  // HOME DATA
  // ------------------------------------------------

  Future<void> getHomeData() async {
    isLoading.value = true;

    try {
      try {
        final response = await HomeService.getHeadlines();
        headlines.value = response.data["docs"] ?? [];
      } catch (e) {
        print("Headline Error: $e");
      }

      try {
        final response = await HomeService.getUpcoming();
        upcomingMatch.value = response.data["data"];
      } catch (e) {
        print("Upcoming Error: $e");
      }

      try {
        final response = await HomeService.getCurrentMatch();
        currentMatch.value = response.data["data"];
      } catch (e) {
        print("Current Error: $e");
      }

      // Overall points table
      try {
        final response = await HomeService.getPointsTable();

        final List data = response.data["data"] ?? [];

        pointsTable.value = data
            .map<PointsTableModel>(
              (item) => PointsTableModel.fromJson(item),
            )
            .toList();
      } catch (e) {
        print("Points Table Error: $e");
      }

      // All matches
      await getMatches();

      // Teams and players mapping
      try {
        final response = await HomeService.getTeams();

        final List data = response.data["docs"] ?? [];

        final Map<int, int> teamMap = {};
        final Map<int, String> positionMap = {};

        for (var team in data) {
          final int teamId = _toInt(team["id"]);
          final List playerList = team["players"] ?? [];

          for (var player in playerList) {
            if (player["id"] != null) {
              final int playerId = _toInt(player["id"]);

              teamMap[playerId] = teamId;
              positionMap[playerId] = player["position"] ?? "-";
            }
          }
        }

        playerTeamIdMap.value = teamMap;
        playerPositionMap.value = positionMap;
      } catch (e) {
        print("Teams mapping Error: $e");
      }

      // Players
      try {
        final response = await HomeService.getPlayersWithStats();

        final List data = response.data["data"] ?? [];

        players.value = data
            .map<Datum>((item) => Datum.fromJson(item))
            .toList();
      } catch (e) {
        print("Players Error: $e");
      }

      // Sponsors
      try {
        final response = await HomeService.getSponsors();

        final sponsorModel = SponsorModel.fromJson(response.data);

        sponsors.value = sponsorModel.docs;
      } catch (e) {
        print("Sponsors Error: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------------------------------------
  // GET MATCHES
  // ------------------------------------------------

  Future<void> getMatches() async {
    try {
      final response = await HomeService.getMatches();

      final data = response.data;

      final List docs = data["docs"] ?? data["data"] ?? [];

      matches.assignAll(docs);

      print("MATCHES DOWNLOADED: ${matches.length}");

      calculateStandings(selectedTableTab.value);
    } catch (e) {
      print("Matches Error: $e");
    }
  }

  // ------------------------------------------------
  // SAFE VALUE CONVERSION
  // ------------------------------------------------

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  // ------------------------------------------------
  // MATCH STATUS
  // ------------------------------------------------

  bool _isCompleted(Map match) {
    final status = (match["status"] ?? "")
        .toString()
        .toLowerCase()
        .replaceAll(" ", "_");

    final completedStatuses = [
      "completed",
      "complete",
      "finished",
      "full_time",
      "fulltime",
      "ft",
      "played",
    ];

    final excludedStatuses = [
      "upcoming",
      "scheduled",
      "pending",
      "live",
      "in_progress",
      "postponed",
      "cancelled",
      "canceled",
      "abandoned",
    ];

    if (excludedStatuses.contains(status)) return false;

    final homeScore = _score(match, true);
    final awayScore = _score(match, false);

    if (homeScore == null || awayScore == null) return false;

    // If backend provides a status, require a recognized completed status.
    if (status.isNotEmpty) {
      return completedStatuses.contains(status);
    }

    return true;
  }

  int? _score(Map match, bool home) {
    final value = home
        ? match["scoreHome"] ?? match["score_home"]
        : match["scoreAway"] ?? match["score_away"];

    if (value == null) return null;

    return int.tryParse(value.toString());
  }

  // ------------------------------------------------
  // CALCULATE HOME / AWAY / OVERALL STANDINGS
  // ------------------------------------------------

  void calculateStandings(String tab) {
    selectedTableTab.value = tab;

    final Map<int, Map<String, dynamic>> table = {};

    // Initialize all teams from the existing points table
    for (final item in pointsTable) {
      table[item.teamId] = {
        "teamId": item.teamId,
        "teamName": item.team.teamName,
        "teamLogo": item.team.teamLogo,
        "played": 0,
        "won": 0,
        "drawn": 0,
        "lost": 0,
        "goalsFor": 0,
        "goalsAgainst": 0,
        "points": 0,
        "form": <String>[],
      };
    }

    for (final rawMatch in matches) {
      if (rawMatch is! Map) continue;

      final match = rawMatch;

      if (!_isCompleted(match)) continue;

      final homeTeam = match["homeTeam"];
      final awayTeam = match["awayTeam"];

      if (homeTeam is! Map || awayTeam is! Map) continue;

      final int homeId = _toInt(homeTeam["id"]);
      final int awayId = _toInt(awayTeam["id"]);

      final homeScore = _score(match, true)!;
      final awayScore = _score(match, false)!;

      if (!table.containsKey(homeId) ||
          !table.containsKey(awayId)) {
        continue;
      }

      // Determine which matches to count
      final bool includeHome =
          tab == "Overall" || tab == "Home";

      final bool includeAway =
          tab == "Overall" || tab == "Away";

      // HOME TEAM STATISTICS
      if (includeHome) {
        _updateTeam(
          table[homeId]!,
          homeScore,
          awayScore,
        );
      }

      // AWAY TEAM STATISTICS
      if (includeAway) {
        _updateTeam(
          table[awayId]!,
          awayScore,
          homeScore,
        );
      }
    }

    final standings = table.values.map((team) {
      return LeagueStanding(
        teamId: team["teamId"],
        teamName: team["teamName"],
        teamLogo: team["teamLogo"],
        played: team["played"],
        won: team["won"],
        drawn: team["drawn"],
        lost: team["lost"],
        goalsFor: team["goalsFor"],
        goalsAgainst: team["goalsAgainst"],
        points: team["points"],
        form: (team["form"] as List<String>).join(),
      );
    }).toList();

    // Sort by points, goal difference, goals scored
    standings.sort((a, b) {
      final points = b.points.compareTo(a.points);
      if (points != 0) return points;

      final gd = b.goalDifference.compareTo(a.goalDifference);
      if (gd != 0) return gd;

      return b.goalsFor.compareTo(a.goalsFor);
    });

    leagueStandings.assignAll(standings);
  }

  // ------------------------------------------------
  // UPDATE TEAM STATISTICS
  // ------------------------------------------------

  void _updateTeam(
    Map<String, dynamic> team,
    int goalsFor,
    int goalsAgainst,
  ) {
    team["played"]++;

    team["goalsFor"] += goalsFor;
    team["goalsAgainst"] += goalsAgainst;

    String result;

    if (goalsFor > goalsAgainst) {
      team["won"]++;
      team["points"] += 3;
      result = "W";
    } else if (goalsFor == goalsAgainst) {
      team["drawn"]++;
      team["points"] += 1;
      result = "D";
    } else {
      team["lost"]++;
      result = "L";
    }

    (team["form"] as List<String>).add(result);
  }

  // ------------------------------------------------
  // TAB SELECTION
  // ------------------------------------------------

  void changeTableTab(String tab) {
    calculateStandings(tab);
  }

  @override
  void onInit() {
    super.onInit();
    getHomeData();
  }
}
