import 'package:flutter/material.dart';

class HighlightView extends StatefulWidget {
  const HighlightView({super.key});

  @override
  State<HighlightView> createState() => _HighlightViewState();
}

class _HighlightViewState extends State<HighlightView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Highlight page"),),
    );
  }
}