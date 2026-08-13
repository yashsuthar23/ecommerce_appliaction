import 'package:flutter/material.dart';
import 'category_ui_screen.dart';

class ClothingScreen extends StatelessWidget {
  const ClothingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryUiScreen(
      title: "Men Clothes",
      categoryId: 19,
      icon: Icons.man,
    );
  }
}
