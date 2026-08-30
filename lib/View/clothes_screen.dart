import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'category_ui_screen.dart';

class ClothingScreen extends StatelessWidget {
  const ClothingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryUiScreen(
      title: 'cat_men_clothes'.tr,
      categoryId: 19,
      icon: Icons.man,
    );
  }
}
