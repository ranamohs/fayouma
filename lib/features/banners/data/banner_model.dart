class BannerModel {
  final int id;
  final BannerName name;
  final String? url;
  final String image;

  BannerModel({
    required this.id,
    required this.name,
    this.url,
    required this.image,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'],
      name: BannerName.fromJson(json['name'] is Map<String,dynamic>?json['name']:{}),
      url: json['url'],
      image: json['image']??'',
    );
  }
}

class BannerName {
  final String ar;
  final String en;

  BannerName({
    required this.ar,
    required this.en,
  });

  factory BannerName.fromJson(Map<String, dynamic> json) {
    return BannerName(
      ar: json['ar'] ?? '',
      en: json['en'] ?? '',
    );
  }
}
