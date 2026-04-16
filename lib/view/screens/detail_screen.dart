import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/models/news_model.dart';
import '../../viewmodel/news_provider.dart';

class DetailScreen extends StatelessWidget {
  final News news;

  const DetailScreen({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NewsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Chi tiết"),
        actions: [
          IconButton(
            icon: Icon(
              provider.isFavorite(news)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () {
              provider.toggleFavorite(news);
            },
          )
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🖼️ IMAGE
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
              child: CachedNetworkImage(
                imageUrl: news.imageUrl,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,

                placeholder: (context, url) =>
                    Container(
                      height: 220,
                      color: Colors.grey[300],
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),

                errorWidget: (context, url, error) => Image.network(
                  "https://picsum.photos/400/200?random=${news.id}",
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // 📄 CONTENT
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 📰 TITLE
                  Text(
                    news.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // 📅 DATE
                  Text(
                    news.date,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 📃 BODY
                  Text(
                    news.body,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ❤️ BUTTON (OPTIONAL)
                  Center(
                    child: ElevatedButton.icon(
                      icon: Icon(
                        provider.isFavorite(news)
                            ? Icons.favorite
                            : Icons.favorite_border,
                      ),
                      label: const Text("Yêu thích"),
                      onPressed: () {
                        provider.toggleFavorite(news);
                      },
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}