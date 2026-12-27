
import 'package:dio/dio.dart';
import 'package:nsfl/utils/dio_connector.dart';

class HomeService {
  static Future<Response> getHeadlines() async {
    return await DioConnector.dio.get("headlines");
  }

  // Fetch all match pages, just like FixturesService.
  static Future<List<dynamic>> getMatches() async {
    final List<dynamic> allMatches = [];

    int page = 1;
    int totalPages = 1;

    do {
      final response = await DioConnector.dio.get(
        'matches',
        queryParameters: {
          'page': page,
          'limit': 100,
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      final data = response.data;

      final List docs = data['docs'] ?? [];

      allMatches.addAll(docs);

      totalPages =
          int.tryParse('${data['totalPages']}') ?? 1;

      print('HOME PAGE: $page / $totalPages');
      print('HOME TOTAL MATCHES: ${allMatches.length}');

      page++;
    } while (page <= totalPages);

    return allMatches;
  }

  static Future<Response> getUpcoming() async {
    return await DioConnector.dio.get("upcoming");
  }

  static Future<Response> getCurrentMatch() async {
    return await DioConnector.dio.get("current");
  }

  static Future<Response> getPointsTable() async {
    return await DioConnector.dio.get(
      "points_table",
      queryParameters: {"season_id": 1},
    );
  }

  static Future<Response> getPlayersWithStats() async {
    return await DioConnector.dio.get(
      "players-with-stats",
      queryParameters: {"page": 1, "limit": 10},
    );
  }

  static Future<Response> getSponsors() async {
    return await DioConnector.dio.get("sponsors");
  }

  static Future<Response> getTeams() async {
    return await DioConnector.dio.get("teams");
  }

    static Future<List<dynamic>> getAllPlayersWithStats() async {
    final rows = <dynamic, dynamic>{};

    for (var page = 1; page <= 50; page++) {
      final response = await DioConnector.dio.get(
        'players-with-stats',
        queryParameters: {'page': page, 'limit': 100},
      );
      final List data = response.data['data'] ?? [];
      final before = rows.length;
      for (final row in data) {
        rows[row['id']] = row;
      }
      if (rows.length == before) break; // no new players
    }

    return rows.values.toList();
  }
}
