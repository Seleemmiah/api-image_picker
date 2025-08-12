import 'dart:convert';

import '../models/post.dart';
import '../services/api_client.dart';

class PostRepository {
  final ApiClient api;

  PostRepository({required this.api});

  /// Fetches a list of posts from the API.
  Future<List<Post>> fetchPosts() async {
    final res = await api.get('/posts');
    if (res.statusCode == 200) {
      try {
        final List<dynamic> list = jsonDecode(res.body) as List<dynamic>;
        return list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
      } catch (e) {
        throw Exception('Failed to parse posts JSON: $e');
      }
    } else {
      throw Exception('Failed to load posts: ${res.statusCode} ${res.body}');
    }
  }

  /// Creates a new post. Returns the created Post.
  Future<Post> createPost(String title, String body, {int userId = 1}) async {
    final res = await api.post(
      '/posts',
      body: jsonEncode({'title': title, 'body': body, 'userId': userId}),
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      try {
        return Post.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      } catch (e) {
        throw Exception('Failed to parse create post response: $e');
      }
    } else {
      throw Exception('Failed to create post: ${res.statusCode} ${res.body}');
    }
  }

  /// Updates an existing post and returns the updated Post.
  Future<Post> updatePost(Post post) async {
    final res = await api.put(
      '/posts/${post.id}',
      body: jsonEncode({'title': post.title, 'body': post.body, 'userId': post.userId}),
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode == 200) {
      try {
        return Post.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      } catch (e) {
        throw Exception('Failed to parse update post response: $e');
      }
    } else {
      throw Exception('Failed to update post: ${res.statusCode} ${res.body}');
    }
  }

  /// Deletes a post by id.
  Future<void> deletePost(int id) async {
    final res = await api.delete('/posts/$id');

    if (res.statusCode == 200 || res.statusCode == 204) {
      return;
    } else {
      throw Exception('Failed to delete post: ${res.statusCode} ${res.body}');
    }
  }
}
