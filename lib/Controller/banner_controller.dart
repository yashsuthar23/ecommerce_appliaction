import 'package:get/get.dart';
import '../api/banner_api.dart';
import '../model/banner_model.dart';

class BannerController extends GetxController {
  final BannerApi api = BannerApi();

  RxBool isLoading = false.obs;

  BannerModel? bannerModel;

  @override
  void onInit() {
    getBannerData();
    super.onInit();
  }

  Future<void> getBannerData() async {
    try {
      isLoading.value = true;

      final response = await api.getBanners();

      bannerModel = BannerModel.fromJson(response.data);
    } catch (e) {
      Get.snackbar('error'.tr, e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
