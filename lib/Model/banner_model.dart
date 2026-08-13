class BannerModel {
  final bool status;
  final String message;
  final BannerData data;

  BannerModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      status: json['status'],
      message: json['message'],
      data: BannerData.fromJson(json['data']),
    );
  }
}

class BannerData {
  final String heroBanner;
  final List<SliderModel> sliders;
  final List<BannerItem> banners;

  BannerData({
    required this.heroBanner,
    required this.sliders,
    required this.banners,
  });

  factory BannerData.fromJson(Map<String, dynamic> json) {
    return BannerData(
      heroBanner: json['hero_banner'],
      sliders: List<SliderModel>.from(
        json['sliders'].map((x) => SliderModel.fromJson(x)),
      ),
      banners: List<BannerItem>.from(
        json['banners'].map((x) => BannerItem.fromJson(x)),
      ),
    );
  }
}

class SliderModel {
  final int id;
  final String photo;
  final String title;
  final String details;
  final String link;

  SliderModel({
    required this.id,
    required this.photo,
    required this.title,
    required this.details,
    required this.link,
  });

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    return SliderModel(
      id: json['id'],
      photo: json['photo'],
      title: json['title'],
      details: json['details'],
      link: json['link'],
    );
  }
}

class BannerItem {
  final int id;
  final String photo;

  BannerItem({required this.id, required this.photo});

  factory BannerItem.fromJson(Map<String, dynamic> json) {
    return BannerItem(id: json['id'], photo: json['photo']);
  }
}
