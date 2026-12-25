import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controller/onboarding_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_color.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  // Moves the artwork up (fraction of screen width).
  // Bigger = logo sits higher. Tune between 0.20 and 0.40.
  static const double _imageLift = 0.30;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColor.background,
        body: Stack(
          children: [
            // ARTWORK: full width, behind the status bar
            Positioned(
              top: -width * _imageLift,
              left: 0,
              right: 0,
              child: Image.asset(
                'assets/images/onboarding.png',
                width: width,
                fit: BoxFit.fitWidth,
                errorBuilder: (_, __, ___) => SizedBox(
                  height: width * 1.4,
                  child: Center(
                    child: Text(
                      'NSFL',
                      style: GoogleFonts.barlowCondensed(
                        color: AppColor.primary,
                        fontSize: 72,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // FADE: blends the artwork into the background
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: width * 1.6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColor.background.withOpacity(0),
                      AppColor.background.withOpacity(0),
                      AppColor.background,
                    ],
                    stops: const [0.0, 0.48, 0.72],
                  ),
                ),
              ),
            ),

            // CONTENT: anchored to the bottom, scrolls on small phones
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(27, 0, 27, 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _content(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content() {
    return [
      // SEASON LABEL
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColor.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            'SEASON 2026',
            style: GoogleFonts.barlow(
              color: AppColor.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),

      // HEADING
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          'WELCOME TO NSFL',
          style: GoogleFonts.barlowCondensed(
            color: AppColor.white,
            fontSize: 38,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
      ),
      const SizedBox(height: 10),

      // DESCRIPTION
      Text(
        'Live scores, fixtures, standings, teams and '
        '\n players from the Nepal School Football League '
        '\n — all in one place.',
        style: GoogleFonts.barlow(
          color: AppColor.grey,
          fontSize: 14,
          height: 1.35,
        ),
      ),
      const SizedBox(height: 14),

      // FEATURE CARDS
      Row(
        children: [
          Expanded(
            child: FeatureCard(
              icon: Icons.calendar_today_outlined,
              title: 'Fixtures &\nresults',
              onTap: () => controller.openPage(AppRoutes.fixtures),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: FeatureCard(
              icon: Icons.emoji_events_outlined,
              title: 'Table & stats',
              onTap: () => controller.openPage(AppRoutes.leagueTable),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: FeatureCard(
              icon: Icons.people_outline_rounded,
              title: 'Teams &\nplayers',
              onTap: () => controller.openPage(AppRoutes.teams),
            ),
          ),
        ],
      ),
      const SizedBox(height: 15),

      // GET STARTED BUTTON
      SizedBox(
        height: 53,
        child: ElevatedButton(
          onPressed: controller.getStarted,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 240, 72, 156),
            foregroundColor: Colors.black,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'GET STARTED',
                style: GoogleFonts.barlowCondensed(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, size: 22),
            ],
          ),
        ),
      ),
      const SizedBox(height: 13),

      // LOGIN COMING SOON
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, color: AppColor.lightGrey, size: 15),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Accounts and log in are coming soon',
              style: GoogleFonts.barlow(
                color: AppColor.lightGrey,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),

      // FOOTER
      Text(
        'By continuing you agree to the Terms and Privacy Policy',
        textAlign: TextAlign.center,
        style: GoogleFonts.barlow(color: AppColor.lightGrey, fontSize: 10),
      ),
    ];
  }
}

// REUSABLE FEATURE CARD
class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;

  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      constraints: const BoxConstraints(minHeight: 101),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF17141B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: AppColor.primary.withOpacity(0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColor.primary, size: 19),
          ),
          const SizedBox(height: 9),
          // Fixed height keeps the icons level across all three cards
          SizedBox(
            height: 30,
            child: Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.barlow(
                  color: AppColor.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}