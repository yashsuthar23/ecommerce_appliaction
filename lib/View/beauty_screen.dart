import 'package:flutter/material.dart';
import 'category_ui_screen.dart';

class BeautyScreen extends StatelessWidget {
  const BeautyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryUiScreen(
      title: "Beauty",
      categoryId: 22,
      icon: Icons.face_retouching_natural,
    );
  }
}
