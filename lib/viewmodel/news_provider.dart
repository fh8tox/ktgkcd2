import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/news_model.dart';
import '../data/services/api_service.dart';

class NewsProvider with ChangeNotifier {
  List<News> _news = [];
  List<News> _favorites = [];

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;

  String searchQuery = '';
  String error = '';

  int page = 1;

  // ===============================
  // 📌 GETTERS
  // ===============================
  List<News> get news {
    if (searchQuery.isEmpty) return _news;
    return _news
        .where((n) =>
        n.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }

  List<News> get favorites => _favorites;

  // ===============================
  // 📥 LOAD DATA
  // ===============================
  Future<void> fetchNews() async {
    try {
      isLoading = true;
      error = '';
      notifyListeners();

      final data = await ApiService.fetchRawNews();

      _news = data.map((e) => News.fromJson(e)).toList();

      page = 1;
      hasMore = true;
    } catch (e) {
      error = "Lỗi tải dữ liệu";
      print(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ===============================
  // 🔄 LOAD MORE
  // ===============================
  Future<void> fetchMore() async {
    if (isLoadingMore || !hasMore) return;

    try {
      isLoadingMore = true;
      notifyListeners();

      final data = await ApiService.fetchRawNews();

      final newData = data.map((e) => News.fromJson(e)).toList();

      if (newData.isEmpty) {
        hasMore = false;
      } else {
        _news.addAll(newData);
        page++;
      }
    } catch (e) {
      print(e);
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  // ===============================
  // ❤️ FAVORITE + SAVE
  // ===============================
  void toggleFavorite(News news) {
    if (_favorites.any((n) => n.id == news.id)) {
      _favorites.removeWhere((n) => n.id == news.id);
    } else {
      _favorites.add(news);
    }

    saveFavorites(); // 👈 LƯU NGAY
    notifyListeners();
  }

  bool isFavorite(News news) {
    return _favorites.any((n) => n.id == news.id);
  }

  // ===============================
  // 💾 SAVE FAVORITES
  // ===============================
  Future<void> saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final data =
    _favorites.map((e) => json.encode(e.toJson())).toList();

    await prefs.setStringList('favorites', data);
  }

  // ===============================
  // 📂 LOAD FAVORITES
  // ===============================
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList('favorites') ?? [];

    _favorites = data
        .map((e) => News.fromMap(json.decode(e)))
        .toList();

    notifyListeners();
  }

  // ===============================
  // 🔍 SEARCH
  // ===============================
  void search(String query) {
    searchQuery = query;
    notifyListeners();
  }
}