import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/news_provider.dart';
import 'detail_screen.dart';
import 'favorite_screen.dart';
import '../widgets/news_skeleton.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final provider =
      Provider.of<NewsProvider>(context, listen: false);

      provider.fetchNews();
      provider.loadFavorites();
    });

    _scrollController.addListener(() {
      final provider =
      Provider.of<NewsProvider>(context, listen: false);

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        provider.fetchMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NewsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("📰 News App"),
        centerTitle: true,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FavoriteScreen()),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          // 🔍 SEARCH
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              onChanged: provider.search,
              decoration: InputDecoration(
                hintText: "Search news...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // 📄 CONTENT
          Expanded(
            child: provider.isLoading
                ? NewsSkeleton()
                : provider.error.isNotEmpty
                ? Center(child: Text(provider.error))
                : provider.news.isEmpty
                ? const Center(child: Text("Không có dữ liệu"))
                : RefreshIndicator(
              onRefresh: provider.fetchNews,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(bottom: 10),
                itemCount: provider.news.length +
                    (provider.isLoadingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == provider.news.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                          child:
                          CircularProgressIndicator()),
                    );
                  }

                  final news = provider.news[index];
                  final isFav =
                  provider.isFavorite(news);

                  return Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius:
                      BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        )
                      ],
                    ),
                    child: Material(
                      borderRadius:
                      BorderRadius.circular(15),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetailScreen(
                                      news: news),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            // 🖼️ IMAGE TO
                            CachedNetworkImage(
                              imageUrl: news.imageUrl,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder:
                                  (context, url) =>
                                  Container(
                                    height: 180,
                                    color:
                                    Colors.grey[300],
                                  ),
                              errorWidget:
                                  (context, url, error) =>
                                  Image.network(
                                    "https://picsum.photos/400/200?random=${news.id}",
                                    height: 180,
                                    width:
                                    double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                            ),

                            // 📰 CONTENT
                            Padding(
                              padding:
                              const EdgeInsets.all(
                                  12),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                                children: [
                                  Text(
                                    news.title,
                                    maxLines: 2,
                                    overflow:
                                    TextOverflow
                                        .ellipsis,
                                    style:
                                    const TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                    ),
                                  ),
                                  const SizedBox(
                                      height: 6),

                                  Text(
                                    news.body,
                                    maxLines: 2,
                                    overflow:
                                    TextOverflow
                                        .ellipsis,
                                    style:
                                    TextStyle(
                                      color:
                                      Colors.grey[700],
                                      fontSize: 13,
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 8),

                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment
                                        .spaceBetween,
                                    children: [
                                      Text(
                                        news.date,
                                        style:
                                        const TextStyle(
                                          fontSize: 12,
                                          color: Colors
                                              .grey,
                                        ),
                                      ),

                                      Icon(
                                        isFav
                                            ? Icons
                                            .favorite
                                            : Icons
                                            .favorite_border,
                                        color: isFav
                                            ? Colors.red
                                            : Colors.grey,
                                      )
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}