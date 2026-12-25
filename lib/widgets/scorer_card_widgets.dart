// lib/widget/scorer_card.dart
import 'package:flutter/material.dart';

/// Takes plain values, so it does not depend on any model.
class ScorerCard extends StatelessWidget {
  const ScorerCard({
    super.key,
    required this.rank,
    required this.name,
    required this.team,
    required this.position,
    required this.goals,
    required this.apps,
  });

  final int rank;
  final String name;
  final String team;
  final String position;
  final int goals;
  final int apps;

  static const _grey = Color(0xFF9A98A0);

  List<String> _words(String text) =>
      text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  // "SARJAK dhoj" -> "Sarjak Dhoj"
  String _titleCase(String text) => _words(text)
      .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');

  String _initials(String text) =>
      _words(text).take(2).map((w) => w[0].toUpperCase()).join();

  // LA Dragons -> LA, DAV Daffey's -> DD, FC Mount Kanjirowa -> MK
  String get _teamShort {
    final words = _words(team).where((w) => w.toUpperCase() != 'FC').toList();
    if (words.isEmpty) return '';
    if (words.first.length == 2) return words.first.toUpperCase();
    return _initials(words.join(' '));
  }

  Color get _teamColor {
    const colors = {
      'LA': Color(0xFF7F1D1D),
      'DD': Color(0xFFB45309),
      'MK': Color(0xFF2563EB),
      'GT': Color(0xFF1E3A8A),
    };
    return colors[_teamShort] ?? const Color(0xFF4B5563);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF18171B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text('$rank',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: rank == 1 ? const Color(0xFFFF2D92) : _grey,
                    fontFamily: 'BarlowCondensed',
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 27,
            backgroundColor: const Color(0xFF242328),
            child: Text(_initials(name),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_titleCase(name),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: _teamColor,
                      child: Text(_teamShort,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('$team · ${_titleCase(position)}',
                          style: const TextStyle(color: _grey, fontSize: 14)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Text('$goals',
                  style: const TextStyle(
                      color: Color(0xFF22C55E),
                      fontFamily: 'BarlowCondensed',
                      fontSize: 34,
                      height: 1.1,
                      fontWeight: FontWeight.bold)),
              Text('GOALS · $apps APPS',
                  style: const TextStyle(
                      color: _grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}