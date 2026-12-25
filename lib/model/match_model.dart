import 'package:nsfl/utils/dio_connector.dart';

class MatchModel {
  final int week;
  final String home, away, homeLogo, awayLogo, status;
  final int? homeScore, awayScore;
  final DateTime? date;
  final bool isFinal;

  const MatchModel({
    required this.week,
    required this.home,
    required this.away,
    required this.homeLogo,
    required this.awayLogo,
    required this.status,
    this.homeScore,
    this.awayScore,
    this.date,
    this.isFinal = false,
  });

  bool get completed => const [
        'completed', 'complete', 'finished', 'full_time', 'ft', 'played',
      ].contains(status);
  bool get homeWon => completed && homeScore! > awayScore!;
  bool get awayWon => completed && awayScore! > homeScore!;

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final status = '${json['status'] ?? ''}'.toLowerCase();
    final home = json['homeTeam'] ?? {};
    final away = json['awayTeam'] ?? {};

    int toInt(dynamic value) => int.tryParse('$value') ?? 0;

    // "storage/abc.png" lives at the site root, not under /api/
    String logo(dynamic team) {
      final url = '${team['team_logo']?['url'] ?? ''}';
      if (url.isEmpty || url.startsWith('http')) return url;
      return Uri.parse(DioConnector.dio.options.baseUrl).resolve('/$url').toString();
    }

    final match = MatchModel(
      week: toInt(json['week']),
      home: '${home['team_name'] ?? '-'}',
      away: '${away['team_name'] ?? '-'}',
      homeLogo: logo(home),
      awayLogo: logo(away),
      status: status,
      date: DateTime.tryParse('${json['match_date']}'),
    );
    if (!match.completed) return match;

    // The API sends null instead of 0 for a team that did not score.
    return match.copyWith(
      homeScore: toInt(json['scoreHome']),
      awayScore: toInt(json['scoreAway']),
    );
  }

  MatchModel copyWith({int? homeScore, int? awayScore, bool? isFinal}) => MatchModel(
        week: week,
        home: home,
        away: away,
        homeLogo: homeLogo,
        awayLogo: awayLogo,
        status: status,
        date: date,
        homeScore: homeScore ?? this.homeScore,
        awayScore: awayScore ?? this.awayScore,
        isFinal: isFinal ?? this.isFinal,
      );
}