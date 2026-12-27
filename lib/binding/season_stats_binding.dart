import 'package:get/get.dart';

import '../../controller/season_stats_controller.dart';

class SeasonStatsBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SeasonStatsController());
}
