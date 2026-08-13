import 'package:flutter/material.dart';
import 'category_ui_screen.dart';

class SportsEntertainmentScreen extends StatelessWidget {
  const SportsEntertainmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: "Sports",
      categoryId: 26,
      icon: Icons.sports_soccer,
    );
  }
}