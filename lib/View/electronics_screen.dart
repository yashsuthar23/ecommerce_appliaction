import 'package:flutter/material.dart';
import 'category_ui_screen.dart';

class ElectronicsScreen extends StatelessWidget {
  const ElectronicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: "Electronics",
      categoryId: 21,
      icon: Icons.electrical_services,
    );
  }
}