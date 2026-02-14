import 'package:flutter/material.dart';
import 'package:flipboard_news/widgets/news_card.dart';
import '../models/article_model.dart';
import '../services/news_service.dart';
import '../widgets/shimmer_loading.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  // _SearchScreenState createState() => _SearchScreenState();
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<ArticleModel> searchResults = [];
  bool isLoading = false;

  Future<void> runSearch(String query) async {
    setState(() {
      isLoading = true;
    });
    try {
      var results = await NewsService().searchNews(query);
      setState(() {
        searchResults = results;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: const InputDecoration(
            hintText: 'Search news...',
            border: InputBorder.none,
          ),
          onChanged: (value) {
            if (value.isNotEmpty) runSearch(value);
          },
        ),
      ),
      body: isLoading
          ? ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) => const NewsCardShimmer(),
            )
          : searchResults.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 150, color: Colors.grey),
                  Text(
                    'No results found',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text('Try searching for something else.'),
                ],
              ),
            )
          : ListView.builder(
              itemCount: searchResults.length,
              itemBuilder: (context, index) {
                return NewsCard(article: searchResults[index]);
              },
            ),
    );
  }
}
