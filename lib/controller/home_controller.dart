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
  var matches = <dynamic>[].obs;

  var selectedTableTab = 'Overall'.obs;
  var leagueStandings = <LeagueStanding>[].obs;

  // HOME DATA

  Future<void> getHomeData() async {
    isLoading.value = true;

    try {
      // Headlines
      try {
        final response = await HomeService.getHeadlines();
        headlines.value = response.data["docs"] ?? [];
      } catch (e) {
        print("Headline Error: $e");
      }

      // Upcoming match
      try {
        final response = await HomeService.getUpcoming();
        upcomingMatch.value = response.data["data"];
      } catch (e) {
        print("Upcoming Error: $e");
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

      // Matches and Grand Finale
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
              positionMap[playerId] =
                  player["position"] ?? "-";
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
        final response =
            await HomeService.getPlayersWithStats();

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

        final sponsorModel =
            SponsorModel.fromJson(response.data);

        sponsors.value = sponsorModel.docs;
      } catch (e) {
        print("Sponsors Error: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }

  // GET MATCHES


 
Future<void> getMatches() async {
  try {
    final data = await HomeService.getMatches();

    matches.assignAll(data);

    print('MATCHES DOWNLOADED: ${matches.length}');

    // Print all downloaded matches
    for (final raw in matches) {
      if (raw is! Map) continue;

      final home = raw['homeTeam'];
      final away = raw['awayTeam'];

      print(
        'MATCH ID: ${raw['id']} | '
        'WEEK: ${raw['week']} | '
        'HOME: ${home is Map ? home['team_name'] : home} | '
        'AWAY: ${away is Map ? away['team_name'] : away} | '
        'SCORE: ${raw['scoreHome']} - ${raw['scoreAway']}',
      );
    }

    selectGrandFinale();

    calculateStandings(selectedTableTab.value);
  } catch (e) {
    print('Matches Error: $e');
  }
}


  // SELECT GRAND FINALE

void selectGrandFinale() {
  final all = matches.whereType<Map>().toList();

  if (all.isEmpty) {
    currentMatch.value = null;
    print('No matches available');
    return;
  }

  // Find the latest week
  final lastWeek = all
      .map((m) => _toInt(m['week']))
      .reduce((a, b) => a > b ? a : b);

  // Get matches from the latest week
  final lastWeekMatches = all
      .where((m) => _toInt(m['week']) == lastWeek)
      .toList();

  // Grand Finale is the only match in the latest week
  if (lastWeekMatches.length == 1) {
    currentMatch.value = lastWeekMatches.first;

    print('GRAND FINALE SELECTED: ${currentMatch.value}');
  } else {
    currentMatch.value = null;

    print('Grand Finale not found');
  }
}


//   void selectGrandFinale() {
//     final all = matches.whereType<Map>().toList();
//   print('HOME MATCHES COUNT: ${matches.length}');

// for (final match in matches) {
//   print('HOME MATCH: $match');
// }
//     if (all.isEmpty) {
//       currentMatch.value = null;
//       return;
//     }

//     // First check for an explicit final label, if provided.
//     for (final match in all) {
//       final stage = (
//         match["stage"] ??
//         match["round"] ??
//         match["type"] ??
//         ""
//       ).toString().toLowerCase();

//       if (stage == "grand finale" ||
//           stage == "grand final" ||
//           stage == "grand_finale" ||
//           stage == "grand_final") {
//         currentMatch.value = match;

//         print("GRAND FINALE: $match");
//         return;
//       }
//     }

//     final lastWeek = all
//         .map((m) => _toInt(m["week"]))
//         .reduce((a, b) => a > b ? a : b);

//     final lastWeekMatches = all
//         .where((m) => _toInt(m["week"]) == lastWeek)
//         .toList();

//     if (lastWeek > 0 && lastWeekMatches.length == 1) {
//       currentMatch.value = lastWeekMatches.first;

//       print("GRAND FINALE: ${currentMatch.value}");
//     } else {
//       currentMatch.value = null;
//       print("Grand Finale not found in downloaded matches");
//     }
//   }

  // GRAND FINALE SCORE (use this in the Home card)

  String get grandFinalScore {
    final match = currentMatch.value;
    if (match is! Map) return 'VS';

    final home = _score(match, true);
    final away = _score(match, false);

    return home == null || away == null ? 'VS' : '$home - $away';
  }

  // SAFE VALUE CONVERSION

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value.toString()) ?? 0;
  }

  // MATCH STATUS
  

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

    if (homeScore == null || awayScore == null) {
      return false;
    }

    if (status.isNotEmpty) {
      return completedStatuses.contains(status);
    }

    return true;
  }

  int? _score(Map match, bool home) {
    final value = home
        ? match["scoreHome"] ?? match["score_home"]
        : match["scoreAway"] ?? match["score_away"];

    if (value != null) return num.tryParse(value.toString())?.toInt();

    // The API sends null instead of 0 in a finished match.
    final status = (match["status"] ?? "")
        .toString()
        .toLowerCase()
        .replaceAll(" ", "_");

    const finished = [
      "completed", "complete", "finished", "full_time",
      "fulltime", "ft", "played",
    ];

    return finished.contains(status) ? 0 : null;
  }

  // CALCULATE STANDINGS

  void calculateStandings(String tab) {
    selectedTableTab.value = tab;

    final Map<int, Map<String, dynamic>> table = {};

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

      final bool includeHome =
          tab == "Overall" || tab == "Home";

      final bool includeAway =
          tab == "Overall" || tab == "Away";

      if (includeHome) {
        _updateTeam(
          table[homeId]!,
          homeScore,
          awayScore,
        );
      }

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

    standings.sort((a, b) {
      final points = b.points.compareTo(a.points);
      if (points != 0) return points;

      final gd =
          b.goalDifference.compareTo(a.goalDifference);
      if (gd != 0) return gd;

      return b.goalsFor.compareTo(a.goalsFor);
    });

    leagueStandings.assignAll(standings);
  }

  // UPDATE TEAM STATISTICS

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

  void changeTableTab(String tab) {
    calculateStandings(tab);
  }

  @override
  void onInit() {
    super.onInit();
    getHomeData();
  }
}