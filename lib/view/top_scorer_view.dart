// lib/view/top_scorer_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/controller/top_scorer_controller.dart';
import 'package:nsfl/widgets/scorer_card_widgets.dart';

const _pink = Color(0xFFFF2D92);
const _surface = Color(0xFF18171B);

class TopScorerView extends GetView<TopScorerController> {
  const TopScorerView({super.key});

  static const _filters = {
    'All': 'All',
    'Forwards': 'Forward',
    'Midfielders': 'Midfield',
    'Defenders': 'Defen',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C0F),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF250F1A), Color(0xFF0F0C0F)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _header(),
              _filterBar(),
              Expanded(child: Obx(_list)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: const CircleAvatar(
              radius: 24,
              backgroundColor: _surface,
              child: Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          const Text('TOP SCORERS',
              style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'BarlowCondensed',
                  fontSize: 34,
                  fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _filterBar() {
    return SizedBox(
      height: 46,
      child: Obx(() {
        final selected = controller.selectedPosition.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            // Filter icon from the design. No action is attached yet.
            const CircleAvatar(
              radius: 23,
              backgroundColor: Color(0xFF3A1528),
              child: Icon(Icons.tune, color: _pink),
            ),
            for (final f in _filters.entries)
              GestureDetector(
                onTap: () => controller.selectPosition(f.value),
                child: Container(
                  margin: const EdgeInsets.only(left: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == f.value ? _pink : _surface,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                        color: selected == f.value ? _pink : Colors.white12),
                  ),
                  child: Text(f.key,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _list() {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator(color: _pink));
    }
    if (controller.error.isNotEmpty) {
      return Center(
        child: TextButton(
          onPressed: controller.loadPlayers,
          child: Text('${controller.error.value}. Tap to retry'),
        ),
      );
    }

    final list = controller.filtered;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        const Text('These names are just getting started.',
            style: TextStyle(color: Color(0xFF9A98A0), fontSize: 16)),
        const SizedBox(height: 16),
        if (list.isEmpty)
          const Center(
            child: Text('No scorers yet',
                style: TextStyle(color: Colors.white54)),
          ),
        for (var i = 0; i < list.length; i++)
                  ScorerCard(
            rank: i + 1,
            name: list[i].name ?? '',
            team: list[i].team?.teamName ?? '',
            position: list[i].position ?? '',
            goals: list[i].goals?.toInt() ?? 0,
            apps: list[i].appearance?.toInt() ?? 0,
            image: list[i].img?.url ?? '',   // this line
          ),
      ],
    );
  }
}