import 'package:get/get.dart';
import 'package:nsfl/binding/home_bindings.dart';

import '../binding/onboarding_binding.dart';
import '../view/onboarding_view.dart';
import '../view/home_view.dart';
import 'app_routes.dart';

class AppPages {

  // AppPages._();

  static final pages = [

    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),

    GetPage(
  name: AppRoutes.home,
  page: () => const HomeView(),
  binding: HomeBinding(),
),

  ];
}