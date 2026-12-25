import 'package:get/get.dart';
import 'package:nsfl/controller/fixture_controller.dart';
// Import your FixturesController

class FixturesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FixturesController>(
      () => FixturesController(Get.arguments),
    );
  }
}