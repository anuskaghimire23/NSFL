// lib/controller/results_controller.dart
import 'package:get/get.dart';
import 'package:nsfl/model/match_model.dart';
import 'package:nsfl/service/match_service.dart';

class ResultsController extends GetxController {
  ResultsController(this._service);

  final FixturesService _service; // same API as Fixtures

  final matches = <MatchModel>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;
  final season = RxnInt();
  final team = RxnString(); // null = all teams

  @override
  void onInit() {
    super.onInit();
    getResults();
  }

  Future<void> getResults() async {
    isLoading.value = true;
    error.value = '';

    try {
      final data = await _service.getMatches();
      matches.assignAll(data.where((m) => m.completed));

      final years = seasons;
      if (!years.contains(season.value)) {
        season.value = years.isEmpty ? null : years.first;
      }
    } catch (e) {
      error.value = 'Could not load results';
      print('Results Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Newest first.
  List<int> get seasons =>
      matches.map((m) => m.date?.year).whereType<int>().toSet().toList()
        ..sort((a, b) => b.compareTo(a));

  List<MatchModel> get _inSeason => matches
      .where((m) => season.value == null || m.date?.year == season.value)
      .toList();

  List<String> get teams =>
      _inSeason.expand((m) => [m.home, m.away]).toSet().toList()..sort();

  /// Grand Finale first, then the newest week.
  Map<String, List<MatchModel>> get sections {
    final selected = team.value;
    final list = _inSeason
        .where((m) =>
            selected == null || m.home == selected || m.away == selected)
        .toList()
      ..sort((a, b) => b.week.compareTo(a.week));

    final result = <String, List<MatchModel>>{};

    final finals = list.where((m) => m.isFinal).toList();
    if (finals.isNotEmpty) result['GRAND FINALE'] = finals;

    for (final m in list.where((m) => !m.isFinal)) {
      result.putIfAbsent('WEEK ${m.week}', () => []).add(m);
    }
    return result;
  }

  void selectSeason(int value) {
    season.value = value;
    team.value = null;
  }
}