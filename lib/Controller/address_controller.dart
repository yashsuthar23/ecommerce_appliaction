import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Api/address_api.dart';
import '../Model/address_model.dart';

class AddressController extends GetxController {
  final AddressApi api = AddressApi();

  RxBool isLoading = false.obs;
  bool isOpeningEditScreen = false;

  Rxn<AddressData> address = Rxn<AddressData>();

  String token = "";

  @override
  void onInit() {
    super.onInit();
    fetchAddress();
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();

    token = prefs.getString("token") ?? prefs.getString("access_token") ?? "";
  }

  Future<void> fetchAddress() async {
    try {
      isLoading.value = true;

      await loadToken();

      if (token.isEmpty) return;

      final response = await api.getAddress(token);

      if (response.status) {
        address.value = response.data;
      }
    } on DioException catch (e) {
      _handleDioError(e, action: "fetch address");
    } finally {
      isLoading.value = false;
    }
  }

  /// Dio throws DioException for network failures AND for any non-2xx HTTP
  /// response (401, 404, 500, etc). Treating all of those as "check your
  /// internet connection" is misleading when the device is online fine but
  /// the backend returned an error — e.g. an expired token, a wrong/missing
  /// endpoint, or a server-side exception. This splits the two cases and
  /// surfaces the real status/message so the actual cause is visible.
  void _handleDioError(DioException e, {required String action}) {
    final isRealConnectivityIssue = e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        (e.type == DioExceptionType.unknown && e.response == null);

    print(
      "DIO ERROR [$action] => type: ${e.type}, statusCode: ${e.response?.statusCode}, "
          "responseBody: ${e.response?.data}, message: ${e.message}",
    );

    if (isRealConnectivityIssue) {
      Get.snackbar(
        "Connection Error",
        "Please check your internet connection and try again.",
      );
      return;
    }

    // We got an actual response from the server — it just wasn't a
    // success. Surface the backend's message and status code if present.
    final status = e.response?.statusCode;
    final data = e.response?.data;
    final serverMessage = (data is Map && data["message"] != null)
        ? data["message"].toString()
        : null;

    Get.snackbar(
      "Error",
      serverMessage ?? "Something went wrong (status $status). Please try again.",
    );
  }

  Future<bool> saveAddress(AddressData data) async {
    try {
      isLoading.value = true;

      await loadToken();

      if (token.isEmpty) {
        Get.snackbar('error'.tr, 'token_not_found'.tr);
        return false;
      }

      final response = await api.saveAddress(token, data);

      print(
        "SAVE ADDRESS RESPONSE => status: ${response.status}, message: ${response.message}",
      );

      if (response.status) {
        address.value = response.data;
        Get.snackbar('success'.tr, response.message);
        return true;
      }

      print(
        "SAVE ADDRESS FAILED, status was false. Message: ${response.message}",
      );
      return false;
    } catch (e) {
      print("SAVE ADDRESS EXCEPTION => $e");
      Get.snackbar('error'.tr, e.toString());

      return false;
    } finally {
      isLoading.value = false;
    }
  }
}