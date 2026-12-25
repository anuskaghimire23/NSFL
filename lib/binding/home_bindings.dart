import 'package:get/get.dart';
import 'package:nsfl/controller/league_table_controller.dart';
import '../controller/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HomeController>(
      HomeController(),
      permanent: true,
    );
    Get.put<LeagueTableController>(
      LeagueTableController(),
      permanent: true,
    );
  }
}
