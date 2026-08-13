import 'package:dio/dio.dart';

class BannerApi {
  final Dio dio = Dio();

  Future<Response> getBanners() async {
    return await dio.get("https://anniecabs.com/emartnew/api/v1/home/banners");
  }
}
