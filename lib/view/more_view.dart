
import 'package:flutter/material.dart';
import 'package:nsfl/widgets/app_bottom_navigation.dart';

class MoreView extends StatelessWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF100D13),
      appBar: AppBar(
        title: const Text(
          'MORE',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF100D13),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'More Options Coming Soon',
          style: TextStyle(color: Colors.white),
        ),
      ),
      bottomNavigationBar:  AppBottomNavigation(
        selectedIndex: 4,
          onTap: (index) {
          // Navigation will be connected in the next step.
        },
      ),
    );
  }
}
