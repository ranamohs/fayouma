class DefaultPageResponse {
  final bool status;
  final String message;
  final DefaultPageData data;

  DefaultPageResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory DefaultPageResponse.fromJson(Map<String, dynamic> json, String languageCode) {
    return DefaultPageResponse(
      status: json['status'],
      message: json['message'][languageCode] ?? '',
      data: DefaultPageData.fromJson(json['data'], languageCode),
    );
  }
}

class DefaultPageData {
  final int id;
  final String name;
  final String body;

  DefaultPageData({
    required this.id,
    required this.name,
    required this.body,
  });

  factory DefaultPageData.fromJson(Map<String, dynamic> json, String languageCode) {
    return DefaultPageData(
      id: json['id'],
      name: json['name'][languageCode] ?? '',
      body: json['body'][languageCode] ?? '',
    );
  }
}
