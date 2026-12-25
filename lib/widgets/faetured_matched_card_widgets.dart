import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/utils/dio_connector.dart';

import '../controller/home_controller.dart';

class FinalMatchCard extends StatelessWidget {
  final HomeController controller;

  const FinalMatchCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final match = _pickMatch();

      if (match == null) {
        return _container(
          SizedBox(
            height: 150,
            child: Center(
              child: controller.isLoading.value
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'No match available',
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ),
        );
      }

      final home = _team(match['homeTeam'], 'Home');
      final away = _team(match['awayTeam'], 'Away');

      final homeScore = _findScore(match, 'home', 'Home');
      final awayScore = _findScore(match, 'away', 'Away');
      final hasScore = homeScore != null && awayScore != null;

    
      if (!hasScore) {
        for (final entry in match.entries) {
          debugPrint('MATCH FIELD ${entry.key}: ${entry.value}');
        }
      }

      // final status = _status(match);
      // final statusText = _isLive(match)
      //     ? 'LIVE'
      //     : _isFinished(match)
      //         ? 'FULL TIME'
      //         : status.replaceAll('_', ' ').toUpperCase();
      final status = _status(match);

final statusText = _isLive(match)
    ? 'LIVE'
    : _isFinished(match)
        ? 'FULL TIME'
        : status.isEmpty
            ? 'UPCOMING'
            : status.replaceAll('_', ' ').toUpperCase();

      final stage = _text(
        match['stage'] ?? match['round'] ?? match['matchType'],
      );
      final venue = _text(match['venue'] ?? match['location']);

      return _container(
        Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'GRAND FINALE',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                const Spacer(),
                Text(
                  'SEASON ${controller.selectedSeason.value}',
                  style: _style(12, FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _teamColumn(home, const Color(0xFF7F1D1D))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
                  child: Column(
                    children: [
                      Text(
                        controller.grandFinalScore,
                        style: _style(26, FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(statusText, style: _style(11, FontWeight.w700)),
                    ],
                  ),
                ),
                Expanded(child: _teamColumn(away, const Color(0xFFDC2626))),
              ],
            ),
            if (venue.isNotEmpty) ...[
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Colors.white,
                    size: 17,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      venue,
                      overflow: TextOverflow.ellipsis,
                      style: _style(12, FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }

Map? _pickMatch() {
  final match = controller.currentMatch.value;

  if (match is Map) {
    return match;
  }

  return null;
}
 
  // Map? _pickMatch() {
  //   final all = controller.matches.whereType<Map>().toList();
  //   final current = controller.currentMatch.value;

  //   if (current is Map && _isLive(current)) return current;

  //   for (final match in all) {
  //     if (_isLive(match)) return match;
  //   }

  //   final finished = all.where(_isFinished).toList();
  //   if (finished.isEmpty) return null;

  //   finished.sort((a, b) => _date(b).compareTo(_date(a)));
  //   return finished.first;
  // }

  String _status(Map match) =>
      (match['status'] ?? '').toString().toLowerCase().replaceAll(' ', '_');

  bool _isLive(Map match) =>
      ['live', 'in_progress'].contains(_status(match));

  // Same rule as the standings: a finished status, or scores with no status.
  bool _isFinished(Map match) {
    final status = _status(match);

    if (status.isEmpty) {
      return (match['scoreHome'] ?? match['score_home']) != null &&
          (match['scoreAway'] ?? match['score_away']) != null;
    }

    return [
      'completed',
      'complete',
      'finished',
      'full_time',
      'fulltime',
      'ft',
      'played',
    ].contains(status);
  }

  DateTime _date(Map match) {
    final value = match['date'] ?? match['matchDate'] ?? match['kickOff'];
    return DateTime.tryParse('$value') ?? DateTime(1970);
  }

  // ---------------- SCORE ----------------

  // side is 'home' or 'away', cap is 'Home' or 'Away'
  int? _findScore(Map match, String side, String cap) {
    final values = [
      match['score$cap'],
      match['score_$side'],
      match['${side}Score'],
      match['${side}_score'],
      match['${side}TeamScore'],
      match['${side}_team_score'],
      match['${side}Goals'],
      match['${side}_goals'],
    ];

    for (final key in ['score', 'result']) {
      final nested = match[key];
      if (nested is Map) {
        values.add(nested[side]);
        values.add(nested['${side}Score']);
      }
    }

    for (final value in values) {
      final score = int.tryParse('$value');
      if (score != null) return score;
    }
    return null;
  }

  // ---------------- TEAM DATA ----------------

  // ({String name, String logo}) _team(dynamic raw, String fallback) {
  //   var name = '';
  //   dynamic logo;
  //   dynamic id = raw;

  //   if (raw is Map) {
  //     id = raw['id'];
  //     name = _text(raw['teamName'] ?? raw['name']);
  //     logo = raw['teamLogo'] ?? raw['logo'];
  //   }

  //   // Fill anything missing from the points table
  //   for (final item in controller.pointsTable) {
  //     if ('${item.teamId}' != '$id') continue;

  //     if (name.isEmpty) name = _text(item.team.teamName);
  //     logo ??= item.team.teamLogo;
  //   }

  //   return (name: name.isEmpty ? fallback : name, logo: _logoUrl(logo));
  // }
  ({String name, String logo}) _team(dynamic raw, String fallback) {
  var name = '';
  dynamic logo;
  dynamic id = raw;

  if (raw is Map) {
    id = raw['id'];

    name = _text(
      raw['team_name'] ?? raw['teamName'] ?? raw['name'],
    );

    logo = raw['team_logo'] ?? raw['teamLogo'] ?? raw['logo'];
  }

  for (final item in controller.pointsTable) {
    if ('${item.teamId}' != '$id') continue;

    if (name.isEmpty) {
      name = _text(item.team.teamName);
    }

    logo ??= item.team.teamLogo;
  }

  return (
    name: name.isEmpty ? fallback : name,
    logo: _logoUrl(logo),
  );
}

  String _text(dynamic value) {
    if (value is Map) return _text(value['name'] ?? value['title']);
    if (value is String) return value.trim();
    return '';
  }

  String _logoUrl(dynamic logo) {
    final url = logo is Map ? '${logo['url'] ?? ''}' : '${logo ?? ''}';
    if (url.isEmpty || url.startsWith('http')) return url;

    return Uri.parse(DioConnector.dio.options.baseUrl).resolve(url).toString();
  }

  String _initials(String name) {
    final words = name.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.first.length == 2 &&
        words.first == words.first.toUpperCase()) {
      return words.first;
    }
    if (words.length == 1) return words.first[0].toUpperCase();

    return '${words[words.length - 2][0]}${words.last[0]}'.toUpperCase();
  }

  // ---------------- UI ----------------

  Widget _container(Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.fromARGB(255, 199, 58, 128), Color.fromARGB(255, 83, 17, 52)],
        ),
      ),
      child: child,
    );
  }

  Widget _teamColumn(({String name, String logo}) team, Color color) {
    final initials = Text(
      _initials(team.name),
      style: _style(19, FontWeight.w900),
    );

    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          foregroundDecoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: team.logo.isEmpty
              ? initials
              : Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.network(
                    team.logo,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Center(child: initials),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          team.name,
          textAlign: TextAlign.center,
          softWrap: true,
          style: _style(12, FontWeight.w700),
        ),
      ],
    );
  }

  TextStyle _style(double size, FontWeight weight) =>
      TextStyle(color: Colors.white, fontSize: size, fontWeight: weight);
}