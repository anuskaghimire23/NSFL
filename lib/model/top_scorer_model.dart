// lib/models/top_scorer_model.dart
class TopScorer {
  final String name;
  final String team;
  final String position; // Forward, Midfielder, Defender
  final int goals;
  final int apps;

  const TopScorer({
    required this.name,
    required this.team,
    required this.position,
    required this.goals,
    required this.apps,
  });

  // Change the keys to match your API response.
  factory TopScorer.fromJson(Map<String, dynamic> json) => TopScorer(
        name: json['name'] ?? '',
        team: json['team'] is Map
            ? json['team']['name'] ?? ''
            : json['team'] ?? '',
        position: _titleCase(json['position'] ?? ''),
        goals: json['goals'] ?? 0,
        apps: json['apps'] ?? 0,
      );

  static String _titleCase(String v) => v.isEmpty
      ? v
      : v[0].toUpperCase() + v.substring(1).toLowerCase();

  String get initials => _letters(name);

  String get teamInitials => _letters(team.replaceFirst(RegExp(r'^FC\s+'), ''));

  static String _letters(String text) => text
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();
}