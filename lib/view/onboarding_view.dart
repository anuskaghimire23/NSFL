
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/onboarding_controller.dart';
import '../utils/app_color.dart';
import '../widgets/primary_button.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColor.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: 1.3,
            colors: [
              Color(0xFF4D1035),
              Color(0xFF190D19),
              AppColor.background,
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ONBOARDING IMAGE
                SizedBox(
                  width: double.infinity,
                  height: screenHeight * 0.45,
                  child: ClipRect(
                    child: Image.asset(
                      'assets/images/onboarding.png',
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Text(
                            'NSFL',
                            style: TextStyle(
                              color: AppColor.primary,
                              fontSize: 65,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // MAIN CONTENT
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.065,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const SizedBox(height: 8),

                      // SEASON LABEL
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'SEASON 2026',
                          style: TextStyle(
                            color: AppColor.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),

                      const SizedBox(height: 23),

                      // WELCOME HEADING
                      const Text(
                        'WELCOME TO NSFL',
                        style: TextStyle(
                          color: AppColor.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          height: 1.1,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // DESCRIPTION
                      const Text(
                        'Live scores, fixtures, standings, teams and '
                        'players from the Nepal School Football League '
                        '— all in one place.',
                        style: TextStyle(
                          color: AppColor.grey,
                          fontSize: 16,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // FEATURE CARDS
                      const Row(
                        children: [

                          Expanded(
                            child: FeatureCard(
                              icon: Icons.calendar_month_rounded,
                              title: 'Fixtures &\nresults',
                            ),
                          ),

                          SizedBox(width: 12),

                          Expanded(
                            child: FeatureCard(
                              icon: Icons.emoji_events_rounded,
                              title: 'Table & stats',
                            ),
                          ),

                          SizedBox(width: 12),

                          Expanded(
                            child: FeatureCard(
                              icon: Icons.groups_rounded,
                              title: 'Teams &\nplayers',
                            ),
                          ),

                        ],
                      ),

                      const SizedBox(height: 18),

                      // GET STARTED BUTTON
                      PrimaryButton(
                        title: 'GET STARTED',
                        onPressed: controller.getStarted,
                      ),

                      const SizedBox(height: 18),

                      // LOGIN COMING SOON
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          Icon(
                            Icons.lock_outline,
                            color: AppColor.lightGrey,
                            size: 16,
                          ),

                          SizedBox(width: 7),

                          Text(
                            'Accounts and log in are coming soon',
                            style: TextStyle(
                              color: AppColor.lightGrey,
                              fontSize: 12,
                            ),
                          ),

                        ],
                      ),

                      const SizedBox(height: 16),

                      // FOOTER
                      const Center(
                        child: Text(
                          'By continuing you agree to the Terms and Privacy Policy',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColor.lightGrey,
                            fontSize: 10,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// REUSABLE FEATURE CARD

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF17141B),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: Colors.white.withOpacity(0.04),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          // CIRCULAR ICON BACKGROUND
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColor.primary.withOpacity(0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColor.primary,
              size: 25,
            ),
          ),

          const SizedBox(height: 12),

          // FEATURE TITLE
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColor.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
