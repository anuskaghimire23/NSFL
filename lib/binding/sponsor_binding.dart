// lib/binding/results_binding.dart
import 'package:get/get.dart';
import 'package:nsfl/controller/sponsor_controller.dart';



class SponsorBinding extends Bindings {
  @override
  void dependencies() {
   
     Get.put<SponsorController>(
      SponsorController(),
      // permanent: true,
    );
  }
}