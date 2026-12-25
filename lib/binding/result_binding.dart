// lib/binding/results_binding.dart
import 'package:get/get.dart';
import 'package:nsfl/controller/result_controller.dart';

import 'package:nsfl/service/match_service.dart';

class ResultsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ResultsController>(
      () => ResultsController(FixturesService()),
    );
  }
}