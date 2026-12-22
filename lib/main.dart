import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/binding/onboarding_binding.dart';
import 'package:nsfl/routes/app_pages.dart';
import 'package:nsfl/view/onboarding_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
        initialBinding: OnboardingBinding(),
      getPages: AppPages.pages,
      home: OnboardingView(),
    );
  }
}

