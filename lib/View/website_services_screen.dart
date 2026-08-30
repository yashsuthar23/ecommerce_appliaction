import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'category_ui_screen.dart';

class WebScreen extends StatelessWidget {
  const WebScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryUiScreen(
      title: 'cat_web_themes'.tr,
      categoryId: 27,
      icon: Icons.web,
    );
  }
}
