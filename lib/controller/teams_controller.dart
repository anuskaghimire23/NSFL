import 'package:get/get.dart';
import 'package:nsfl/controller/home_controller.dart';
import 'package:nsfl/model/team_model.dart';
import 'package:nsfl/service/team_service.dart';

class TeamsController extends GetxController {
  final teams = <Doc>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;
  final search = ''.obs;
  final sortBy = 'Table position'.obs;

  final sortOptions = const ['Table position', 'A–Z', 'Oldest', 'Location'];

  @override
  void onInit() {
    super.onInit();
    getTeams();
  }

  Future<void> getTeams() async {
    isLoading.value = true;
    error.value = '';

    try {
      final response = await TeamService.getTeams();
      teams.assignAll(TeamModel.fromJson(response.data).docs);
    } catch (e) {
      error.value = 'Could not load teams';
      print('Teams Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Team ids in league order, taken from the home points table
  List<int> get _tableOrder {
    if (!Get.isRegistered<HomeController>()) return [];

    final rows = [...Get.find<HomeController>().pointsTable];

    rows.sort((a, b) {
      final points = b.points.compareTo(a.points);
      if (points != 0) return points;

      final gd = (b.goalsFor - b.goalsAgainst)
          .compareTo(a.goalsFor - a.goalsAgainst);
      if (gd != 0) return gd;

      return b.goalsFor.compareTo(a.goalsFor);
    });

    return rows.map<int>((row) => row.teamId).toList();
  }

  List<Doc> get visibleTeams {
    final query = search.value.trim().toLowerCase();
    final sort = sortBy.value;
    final order = _tableOrder;

    final list = teams
        .where((t) => (t.teamName ?? '').toLowerCase().contains(query))
        .toList();

    int position(Doc team) {
      final index = order.indexOf(team.id ?? -1);
      return index == -1 ? 999 : index;
    }

    int year(Doc team) => int.tryParse(team.foundedYear ?? '') ?? 9999;

    list.sort((a, b) {
      switch (sort) {
        case 'A–Z':
          return (a.teamName ?? '').compareTo(b.teamName ?? '');
        case 'Oldest':
          return year(a).compareTo(year(b));
        case 'Location':
          return (a.stadium ?? '').compareTo(b.stadium ?? '');
        default:
          return position(a).compareTo(position(b));
      }
    });

    return list;
  }
}
