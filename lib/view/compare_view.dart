import 'package:flutter/material.dart';

class CompareView extends StatefulWidget {
  const CompareView({super.key});

  @override
  State<CompareView> createState() => _CompareViewState();
}

class _CompareViewState extends State<CompareView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Compare page"),),
    );
  }
}