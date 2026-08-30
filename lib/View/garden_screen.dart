import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'category_ui_screen.dart';

class HGardenScreen extends StatelessWidget {
  const HGardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: 'cat_home'.tr,
      categoryId: 25,
      icon: Icons.chair_alt,
    );
  }
}