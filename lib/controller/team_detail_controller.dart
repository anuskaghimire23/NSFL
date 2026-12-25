import 'package:get/get.dart';
import 'package:nsfl/model/match_model.dart';
import 'package:nsfl/model/team_model.dart';
import 'package:nsfl/service/match_service.dart';
import 'package:nsfl/service/team_service.dart';

class TeamDetailController extends GetxController {
  late final int teamId;

  final team = Rxn<Doc>();
  final isLoading = false.obs;
  final error = ''.obs;
  final tab = 'Squad'.obs;
  final filter = 'All'.obs;

  // Matches tab
  final allMatches = <MatchModel>[].obs;
  final matchesLoading = false.obs;
  final matchesError = ''.obs;

  final filters = const ['All', 'GK', 'DEF', 'MID', 'FWD'];

  final groups = const {
    'GK': 'GOALKEEPERS',
    'DEF': 'DEFENDERS',
    'MID': 'MIDFIELDERS',
    'FWD': 'FORWARDS',
    'OTHER': 'OTHER PLAYERS',
  };

  @override
  void onInit() {
    super.onInit();
    teamId = Get.arguments as int;
    getTeam();
    getMatches();
  }

  Future<void> getMatches() async {
    matchesLoading.value = true;
    matchesError.value = '';

    try {
      allMatches.assignAll(await FixturesService().getMatches());
    } catch (e) {
      matchesError.value = 'Could not load matches';
      print('Team Matches Error: $e');
    } finally {
      matchesLoading.value = false;
    }
  }

  // MatchModel has no team ids, so teams are matched by name.
  String _clean(String? name) => (name ?? '').trim().toLowerCase();

  bool isHome(MatchModel m) =>
      _clean(m.home) == _clean(team.value?.teamName);

  List<MatchModel> get _ownMatches {
    final name = _clean(team.value?.teamName);
    return allMatches
        .where((m) => _clean(m.home) == name || _clean(m.away) == name)
        .toList();
  }

  /// Latest season this team played in.
  int? get season {
    final years = _ownMatches.map((m) => m.date?.year).whereType<int>();
    return years.isEmpty ? null : years.reduce((a, b) => a > b ? a : b);
  }

  /// Week 1 first, Grand Finale last.
  List<MatchModel> get teamMatches {
    final year = season;
    return _ownMatches
        .where((m) => year == null || m.date?.year == year)
        .toList()
      ..sort((a, b) => a.week.compareTo(b.week));
  }

  /// League record. The Grand Finale is not counted.
  ({int played, int won, int drawn, int lost, int points}) get stats {
    var won = 0, drawn = 0, lost = 0;

    for (final m in teamMatches.where((m) => m.completed && !m.isFinal)) {
      final ours = isHome(m) ? m.homeScore! : m.awayScore!;
      final theirs = isHome(m) ? m.awayScore! : m.homeScore!;

      if (ours > theirs) {
        won++;
      } else if (ours == theirs) {
        drawn++;
      } else {
        lost++;
      }
    }

    return (
      played: won + drawn + lost,
      won: won,
      drawn: drawn,
      lost: lost,
      points: won * 3 + drawn,
    );
  }

  Future<void> getTeam() async {
    isLoading.value = true;
    error.value = '';

    try {
      final response = await TeamService.getTeam(teamId);
      dynamic data = response.data;

      // The team may be wrapped in "data", "doc" or "docs"
      data = data['data'] ?? data['doc'] ?? data['docs'] ?? data;
      if (data is List) data = data.first;

      team.value = Doc.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      error.value = 'Could not load this team';
      print('Team Detail Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String groupOf(String? position) {
    final p = (position ?? '').trim().toLowerCase();

    if (p.startsWith('goal') || p == 'gk') return 'GK';
    if (p.startsWith('def') || ['cb', 'lb', 'rb'].contains(p)) return 'DEF';
    if (p.startsWith('mid') || ['cm', 'dm', 'am'].contains(p)) return 'MID';
    if (p.startsWith('for') ||
        p.startsWith('str') ||
        p.startsWith('att') ||
        ['fwd', 'st', 'lw', 'rw'].contains(p)) {
      return 'FWD';
    }
    return 'OTHER';
  }

  // Coaches and officials come inside "players" in the API
  bool isStaff(Player p) {
    final role = (p.position ?? '').toLowerCase();
    final staffRole = ['coach', 'manager', 'official', 'physio']
        .any((word) => role.contains(word));

    return staffRole || (p.jersey == null && groupOf(p.position) == 'OTHER');
  }

  List<Player> get squad =>
      (team.value?.players ?? <Player>[]).where((p) => !isStaff(p)).toList();

  List<Player> playersIn(String group) {
    return squad.where((p) => groupOf(p.position) == group).toList();
  }

  // Team manager first, then everyone else on the staff
  List<({String name, String role, String? image})> get staff {
    final manager = (team.value?.teamManager ?? '').trim();
    final others = (team.value?.players ?? <Player>[]).where(isStaff);
    final list = <({String name, String role, String? image})>[];

    String? managerImage;
    for (final p in others) {
      final name = (p.name ?? '').trim();

      if (name.toLowerCase() == manager.toLowerCase()) {
        managerImage = p.img?.url;
        continue;
      }

      final role = (p.position ?? '').replaceAll('_', ' ').trim();
      list.add((
        name: name,
        role: role.isEmpty || role == '-' ? 'STAFF' : role.toUpperCase(),
        image: p.img?.url,
      ));
    }

    if (manager.isNotEmpty) {
      list.insert(
        0,
        (name: manager, role: 'TEAM MANAGER', image: managerImage),
      );
    }

    return list;
  }
}