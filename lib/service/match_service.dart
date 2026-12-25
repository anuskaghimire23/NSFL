import 'package:dio/dio.dart';
import 'package:nsfl/model/match_model.dart';
import 'package:nsfl/utils/dio_connector.dart';

class FixturesService {
  Future<List<MatchModel>> getMatches() async {
    final List<MatchModel> allMatches = [];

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

      allMatches.addAll(
        docs.map(
          (item) => MatchModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        ),
      );

      totalPages = int.tryParse(
            '${data['totalPages']}',
          ) ??
          1;

      print('PAGE: $page / $totalPages');
      print('TOTAL MATCHES: ${allMatches.length}');

      page++;
    } while (page <= totalPages);

    return _markFinal(allMatches);
  }

  List<MatchModel> _markFinal(List<MatchModel> all) {
    if (all.isEmpty) return all;

    final last = all
        .map((m) => m.week)
        .reduce((a, b) => a > b ? a : b);

    if (all.where((m) => m.week == last).length != 1) {
      return all;
    }

    return all.map((m) {
      return m.week == last
          ? m.copyWith(isFinal: true)
          : m;
    }).toList();
  }
}