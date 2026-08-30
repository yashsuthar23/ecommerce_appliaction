import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'category_ui_screen.dart';

class BeautyScreen extends StatelessWidget {
  const BeautyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryUiScreen(
      title: 'cat_beauty'.tr,
      categoryId: 22,
      icon: Icons.face_retouching_natural,
    );
  }
}
