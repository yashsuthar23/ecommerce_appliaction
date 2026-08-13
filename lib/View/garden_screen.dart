import 'package:flutter/material.dart';
import 'category_ui_screen.dart';

class HGardenScreen extends StatelessWidget {
  const HGardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: "Home",
      categoryId: 25,
      icon: Icons.chair_alt,
    );
  }
}