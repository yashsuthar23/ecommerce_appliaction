import 'dart:convert';
import 'package:dio/dio.dart';

import '../Model/address_model.dart';

class AddressApi {
  final Dio dio = Dio();

  static const String addressUrl =
      "https://anniecabs.com/emartnew/api/v1/addresses";

  Future<AddressModel> getAddress(String token) async {
    final response = await dio.get(
      addressUrl,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      ),
    );

    return AddressModel.fromJson(response.data);
  }

  Future<AddressModel> saveAddress(String token, AddressData address) async {
    final payload = address.toJson();

    // TEMP DEBUG — remove once ship_address2/bill_address2 update is
    // confirmed working end to end. This proves what the client actually
    // sends over the wire, independent of anything the backend does with it.
    // ignore: avoid_print
    print("SAVE ADDRESS REQUEST PAYLOAD => ${jsonEncode(payload)}");

    final response = await dio.post(
      addressUrl,
      data: payload,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      ),
    );

    // TEMP DEBUG — the raw response body, before any model parsing. If
    // ship_address2 here still shows the old value, the backend is not
    // persisting/echoing the update — the payload above will confirm the
    // client sent the right thing.
    // ignore: avoid_print
    print("SAVE ADDRESS RAW RESPONSE => ${jsonEncode(response.data)}");

    return AddressModel.fromJson(response.data);
  }
}
