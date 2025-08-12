// test/post_repository_test.dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import '../lib/services/api_client.dart';
import '../lib/repositories/post_repository.dart';

void main() {
  test('fetchPosts returns parsed posts', () async {
    final mockClient = MockClient((request) async {
      final body = jsonEncode([
        {'id': 1, 'userId': 1, 'title': 't', 'body': 'b'}
      ]);
      return http.Response(body, 200, headers: {'content-type': 'application/json'});
    });

    final api = ApiClient(baseUrl: 'https://example.com', httpClient: mockClient);
    final repo = PostRepository(api: api);

    final posts = await repo.fetchPosts();
    expect(posts.length, 1);
    expect(posts[0].id, 1);
    expect(posts[0].title, 't');
  });
}
