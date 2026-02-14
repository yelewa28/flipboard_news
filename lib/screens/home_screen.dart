import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../widgets/no_internet_widget.dart';
import '../widgets/news_card.dart';
import '../models/article_model.dart';
import '../services/news_service.dart';
import '../widgets/shimmer_loading.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<ArticleModel>> newsFuture;

  List<String> categories = [
    'General',
    'Business',
    'Technology',
    'Sports',
    'Science',
    'Health',
    'Entertainment',
  ];
  String selectedCategory = 'general';

  @override
  void initState() {
    super.initState();
    newsFuture = NewsService().getNews(category: selectedCategory);
  }

  void updateCategory(String category) {
    setState(() {
      selectedCategory = category;
      newsFuture = NewsService().getNews(category: selectedCategory);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.all(8.0),
          child: Image.asset("assets/logo.png", fit: BoxFit.contain),
        ),
        title: const Text(
          'Flipboard News',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              Navigator.pushNamed(context, '/search');
            },
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder(
        stream: Connectivity().onConnectivityChanged,
        builder: (context, asyncSnapshot) {
          final connectivityResult = asyncSnapshot.data;
          bool isOffline =
              connectivityResult?.contains(ConnectivityResult.none) ?? false;
          if (isOffline) {
            return const NoInternetWidget();
          }
          return Column(
            children: [
              SizedBox(
                height: 60.0,
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategory = categories[index].toLowerCase();
                          newsFuture = NewsService().getNews(
                            category: selectedCategory,
                          );
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.all(8.0),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10.0,
                          horizontal: 20.0,
                        ),
                        decoration: BoxDecoration(
                          color:
                              selectedCategory ==
                                  categories[index].toLowerCase()
                              ? Theme.of(context).primaryColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: Center(
                          child: Text(
                            categories[index],
                            style: TextStyle(
                              color:
                                  selectedCategory ==
                                      categories[index].toLowerCase()
                                  ? Colors.white
                                  : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: FutureBuilder<List<ArticleModel>>(
                  future: newsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return ListView.builder(
                        itemCount: 5,
                        itemBuilder: (context, index) =>
                            const NewsCardShimmer(),
                      );
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('No news articles available.'),
                      );
                    } else {
                      List<ArticleModel> articles = snapshot.data!;
                      return RefreshIndicator(
                        color: Theme.of(context).primaryColor,
                        backgroundColor: Colors.white,
                        onRefresh: () async {
                          setState(() {
                            newsFuture = NewsService().getNews(
                              category: selectedCategory,
                            );
                          });
                          await newsFuture;
                        },
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          itemCount: articles.length,
                          itemBuilder: (context, index) {
                            return NewsCard(article: articles[index]);
                          },
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
