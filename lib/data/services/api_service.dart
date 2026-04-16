import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String apiKey = "d5ea258bbd4a257f0d8df2046965fade"; // 👈 thay vào đây

  static Future<List<dynamic>> fetchRawNews() async {
    final url =
        "https://gnews.io/api/v4/top-headlines?lang=en&max=20&token=$apiKey";

    final res = await http.get(Uri.parse(url));

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return data['articles'];
    } else {
      throw Exception("API error: ${res.statusCode}");
    }
  }
}