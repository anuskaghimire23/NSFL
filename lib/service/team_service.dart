import 'package:dio/dio.dart';
import 'package:nsfl/utils/dio_connector.dart';

class TeamService {
  static Future<Response> getTeams() {
    return DioConnector.dio.get('teams');
  }

  static Future<Response> getTeam(int id) {
    return DioConnector.dio.get('teams/$id');
  }

  static Future<Response> getPlayers({int page = 1}) {
    return DioConnector.dio.get(
      'players',
      queryParameters: {'page': page, 'limit': 100},
    );
  }
}
