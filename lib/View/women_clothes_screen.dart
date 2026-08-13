import 'package:flutter/material.dart';
import 'category_ui_screen.dart';

class WomenClothingScreen extends StatelessWidget {
  const WomenClothingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: "Women Clothes",
      categoryId: 18,
      icon: Icons.woman,
    );
  }
}