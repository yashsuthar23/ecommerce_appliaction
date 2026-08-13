import 'package:flutter/material.dart';
import 'category_ui_screen.dart';

class WebScreen extends StatelessWidget {
  const WebScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryUiScreen(
      title: "Web Themes",
      categoryId: 27,
      icon: Icons.web,
    );
  }
}
