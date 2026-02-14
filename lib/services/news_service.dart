import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class NewsService {
  final String apiKey = '0c6fdd9da8f745ba99d52f8525cb82f2';

  Future<List<ArticleModel>> getNews({String category = 'general'}) async {
    Uri url = Uri.parse(
      'https://newsapi.org/v2/top-headlines?country=us&category=$category&apiKey=$apiKey',
    );
    http.Response response = await http.get(url);
    if (response.statusCode == 200) {
      Map<String, dynamic> jsonData = jsonDecode(response.body);
      List<dynamic> articles = jsonData['articles'];
      List<ArticleModel> articlesList = [];

      for (var item in articles) {
        ArticleModel articleModel = ArticleModel.fromJson(item);
        articlesList.add(articleModel);
      }

      return articlesList;
    } else {
      return [];
    }
  }

  Future<List<ArticleModel>> searchNews(String query) async {
    Uri url = Uri.parse(
      'https://newsapi.org/v2/everything?q=$query&apiKey=$apiKey',
    );
    http.Response response = await http.get(url);

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonData = jsonDecode(response.body);
      List<dynamic> articles = jsonData['articles'];
      List<ArticleModel> articlesList = [];
      for (var item in articles) {
        ArticleModel articleModel = ArticleModel.fromJson(item);
        articlesList.add(articleModel);
      }
      return articlesList;
    } else {
      return [];
    }
  }
}
