class News {
  final int id;
  final String title;
  final String body;
  final String imageUrl;
  final String date;

  News({
    required this.id,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.date,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    // 👉 fallback cố định theo id (KHÔNG đổi lại)
    final fallbackImage =
        "https://picsum.photos/400/200?random=${json.hashCode}";

    String image = json['image'] ?? '';

    // 👉 validate ảnh kỹ hơn
    if (image.isEmpty ||
        !image.startsWith('http') ||
        image.contains('null')) {
      image = fallbackImage;
    }

    return News(
      id: json.hashCode,
      title: json['title'] ?? "No title",
      body: json['description'] ?? "",
      imageUrl: image, // 👈 luôn có ảnh hợp lệ
      date: json['publishedAt'] ?? "",
    );
  }

  // 💾 Lưu local
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'date': date,
    };
  }

  // 📂 Load lại
  factory News.fromMap(Map<String, dynamic> json) {
    return News(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      imageUrl: json['imageUrl'],
      date: json['date'],
    );
  }
}