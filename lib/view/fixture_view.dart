
import 'package:flutter/material.dart';
import 'package:nsfl/widgets/app_bottom_navigation.dart';

class FixturesView extends StatelessWidget {
  const FixturesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF100D13),
      appBar: AppBar(
        title: const Text('FIXTURES'),
        backgroundColor: const Color(0xFF100D13),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Fixtures Coming Soon',
          style: TextStyle(color: Colors.white),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 1,
        onTap: (index) {
          // Navigation will be connected in the next step.
        },
      ),
    );
  }
}
