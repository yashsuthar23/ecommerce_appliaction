import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'category_ui_screen.dart';

class VehicleAccessoriesScreen extends StatelessWidget {
  const VehicleAccessoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  CategoryUiScreen(
      title: 'cat_car_accessories'.tr,
      categoryId: 28,
      icon: Icons.directions_car,
    );
  }
}