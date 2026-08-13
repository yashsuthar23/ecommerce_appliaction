import 'package:get/get.dart';
import '../api/category_api.dart';
import '../model/category_model.dart';

class CategoryController extends GetxController {
  var isLoading = false.obs;

  RxList<CategoryData> categoryList = <CategoryData>[].obs;

  @override
  void onInit() {
    fetchCategories();
    super.onInit();
  }

  Future<void> fetchCategories() async {
    try {
      isLoading(true);

      final result = await CategoryApi.getCategories();

      if (result != null) {
        categoryList.assignAll(result.data);

        categoryList.sort(
              (a, b) => a.name.toLowerCase().compareTo(
            b.name.toLowerCase(),
          ),
        );
      }
    } finally {
      isLoading(false);
    }
  }
}
