class CategoryModel {
  final int id;
  final CategoryName name;
  final String image;

  CategoryModel({
    required this.id,
    required this.name,
    required this.image,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: CategoryName.fromJson(json['name'] ?? const <String, dynamic>{}),
      image: json['image'] ?? '',
    );
  }
}

class CategoryName {
  final String ar;
  final String en;

  CategoryName({
    required this.ar,
    required this.en,
  });

  factory CategoryName.fromJson(Map<String, dynamic> json) {
    return CategoryName(
      ar: json['ar'] ?? '',
      en: json['en'] ?? '',
    );
  }
}
