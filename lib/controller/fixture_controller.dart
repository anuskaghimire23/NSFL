import 'package:flutter/material.dart' show DateUtils;
import 'package:get/get.dart';
import 'package:nsfl/model/match_model.dart';
import 'package:nsfl/service/match_service.dart';


enum FixtureTab { all, today, upcoming }

class FixturesController extends GetxController {
  FixturesController(this._service);

  final FixturesService _service;

  final matches = <MatchModel>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;
  final tab = FixtureTab.all.obs;
  final week = RxnInt();
  final team = RxnString();

  @override
  void onInit() {
    super.onInit();
    getMatches();
  }

  
  Future<void> getMatches() async {
  isLoading.value = true;
  error.value = '';

  try {
    final data = await _service.getMatches();

    matches.assignAll(data);

    print('TOTAL MATCHES: ${matches.length}');
    print('ALL WEEKS: $weeks');
    print('SELECTED WEEK: ${week.value}');
  } catch (e) {
    error.value = 'Could not load fixtures';
    print('Fixtures Error: $e');
  } finally {
    isLoading.value = false;
  }
}

  String get season {
    final years = matches.map((m) => m.date?.year).whereType<int>().toList()..sort();
    return years.isEmpty ? '' : '${years.last}';
  }

  List<int> get weeks =>
      matches.where((m) => !m.isFinal).map((m) => m.week).toSet().toList()..sort();

  List<String> get teams =>
      matches.expand((m) => [m.home, m.away]).toSet().toList()..sort();

  // Newest week first; the final sits after the latest week, as in the design.
  Map<String, List<MatchModel>> get sections {
    final selectedTab = tab.value;
    final selectedWeek = week.value;
    final selectedTeam = team.value;
    final now = DateTime.now();

    final list = matches.where((m) {
      final inTab = switch (selectedTab) {
        FixtureTab.all => true,
        FixtureTab.today => m.date != null && DateUtils.isSameDay(m.date, now),
        FixtureTab.upcoming => !m.completed,
      };
      return inTab &&
          (selectedWeek == null || m.week == selectedWeek) &&
          (selectedTeam == null || m.home == selectedTeam || m.away == selectedTeam);
    }).toList()
      ..sort((a, b) => selectedTab == FixtureTab.upcoming
          ? a.week.compareTo(b.week)
          : b.week.compareTo(a.week));

    final result = <String, List<MatchModel>>{};
    for (final m in list.where((m) => !m.isFinal)) {
      result.putIfAbsent('WEEK ${m.week}', () => []).add(m);
    }

    final finals = list.where((m) => m.isFinal).toList();
    if (finals.isEmpty) return result;

    final entries = result.entries.toList();
    entries.insert(entries.isEmpty ? 0 : 1, MapEntry('GRAND FINALE', finals));
    return Map.fromEntries(entries);
  }

  void toggleWeek(int value) => week.value = week.value == value ? null : value;
}