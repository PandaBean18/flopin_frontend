class Sticker {
  final String id;
  final String name;
  final String url;

  Sticker({
    required this.id,
    required this.name,
    required this.url,
  });

  factory Sticker.fromJson(Map<String, dynamic> json) {
    return Sticker(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      url: json['url'] ?? '',
    );
  }
}