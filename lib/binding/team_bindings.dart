import 'package:get/get.dart';
import 'package:nsfl/controller/player_controller.dart';
import 'package:nsfl/controller/team_detail_controller.dart';
import 'package:nsfl/controller/teams_controller.dart';
import 'package:nsfl/controller/top_scorer_controller.dart';

class TeamsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<TeamsController>(TeamsController());
  }
}

class TeamDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<TeamDetailController>(TeamDetailController());
  }
}

class PlayerBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<PlayerController>(PlayerController());
     Get.put<TopScorerController>(TopScorerController());
  }
}