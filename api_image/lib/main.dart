// lib/main.dart
import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'models/post.dart';
import 'repositories/post_repository.dart';
import 'services/api_client.dart';
import 'screens/posts_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ApiClient for jsonplaceholder posts
    final apiClient = ApiClient(baseUrl: 'https://jsonplaceholder.typicode.com');
    final repo = PostRepository(api: apiClient);

    return MaterialApp(
      title: 'Flutter API examples',
      theme: ThemeData(primarySwatch: Colors.grey),
      home: PostsPage(repository: repo),
      debugShowCheckedModeBanner: false,
    );
  }
}
