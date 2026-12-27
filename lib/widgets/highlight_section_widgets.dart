import 'package:flutter/material.dart';
import 'package:nsfl/controller/home_controller.dart';

class HighlightSection extends StatefulWidget {
  const HighlightSection({super.key, required HomeController controller});

  @override
  State<HighlightSection> createState() => _HighlightSectionState();
}

class _HighlightSectionState extends State<HighlightSection> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(),
    );
  }
}