import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'category_ui_screen.dart';

class MedHealthScreen extends StatelessWidget {
  const MedHealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: 'cat_medicine'.tr,
      categoryId: 25,
      icon: Icons.medical_services,
    );
  }
}