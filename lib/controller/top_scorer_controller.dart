// lib/controller/top_scorer_controller.dart
import 'package:get/get.dart';
import 'package:nsfl/model/player_model.dart';
import 'package:nsfl/service/team_service.dart';

class TopScorerController extends GetxController {
  final players = <Doc>[].obs;
  final selectedPosition = 'All'.obs;
  final isLoading = false.obs;
  final error = ''.obs;

  List<Doc> get filtered {
    final selected = selectedPosition.value.toLowerCase();
    return players
        .where((p) =>
            selected == 'all' ||
            (p.position ?? '').toLowerCase().contains(selected))
        .take(5) // top 5, like the website
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadPlayers();
  }

  Future<void> loadPlayers() async {
    try {
      isLoading.value = true;
      error.value = '';

      // The API is paginated, so read every page before sorting.
      final all = <Doc>[];
      var page = 1;
      var lastPage = 1;
      do {
        final response = await TeamService.getPlayers(page: page);
        final result =
            PlayerModel.fromJson(Map<String, dynamic>.from(response.data));
        all.addAll(result.docs);
        lastPage = result.meta?.lastPage?.toInt() ?? 1;
        page++;
      } while (page <= lastPage);

      final scorers = all.where((p) => (p.goals ?? 0) > 0).toList()
        ..sort((a, b) => (b.goals ?? 0).compareTo(a.goals ?? 0));
      players.assignAll(scorers);
    } catch (e) {
      error.value = 'Could not load top scorers';
    } finally {
      isLoading.value = false;
    }
  }

  void selectPosition(String position) => selectedPosition.value = position;
}