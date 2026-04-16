import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/news_provider.dart';
import 'detail_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FavoriteScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NewsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorites"),
      ),
      body: provider.favorites.isEmpty
          ? const Center(child: Text("No favorites yet"))
          : ListView.builder(
        itemCount: provider.favorites.length,
        itemBuilder: (context, index) {
          final news = provider.favorites[index];

          return Card(
            margin: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailScreen(news: news),
                  ),
                );
              },
              child: Row(
                children: [
                  // 🖼️ IMAGE
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      bottomLeft: Radius.circular(10),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: news.imageUrl,
                      width: 100,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: Colors.grey[300]),
                      errorWidget: (context, url, error) =>
                          Image.network(
                            "https://picsum.photos/100/80?random=${news.id}",
                            fit: BoxFit.cover,
                          ),
                    ),
                  ),

                  // 📰 TEXT
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            news.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            news.date,
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ❤️ nút bỏ favorite
                  IconButton(
                    icon: const Icon(Icons.favorite,
                        color: Colors.red),
                    onPressed: () {
                      provider.toggleFavorite(news);
                    },
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}