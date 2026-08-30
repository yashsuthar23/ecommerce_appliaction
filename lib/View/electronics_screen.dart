import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'category_ui_screen.dart';

class ElectronicsScreen extends StatelessWidget {
  const ElectronicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: 'cat_electronics'.tr,
      categoryId: 21,
      icon: Icons.electrical_services,
    );
  }
}