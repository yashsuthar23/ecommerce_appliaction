import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'category_ui_screen.dart';

class WomenClothingScreen extends StatelessWidget {
  const WomenClothingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: 'cat_women_clothes'.tr,
      categoryId: 18,
      icon: Icons.woman,
    );
  }
}