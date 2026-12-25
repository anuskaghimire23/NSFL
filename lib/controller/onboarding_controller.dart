import 'package:get/get.dart';

import '../routes/app_routes.dart';

class OnboardingController extends GetxController {

  void getStarted() {
    Get.offNamed(AppRoutes.home);
  }

  // Opens Home first, so the back button returns to Home.
  void openPage(String route) {
    Get.offNamed(AppRoutes.home);
    Get.toNamed(route);
  }

}