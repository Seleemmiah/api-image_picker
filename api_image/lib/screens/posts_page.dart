// lib/screens/posts_page.dart
import 'package:api_image/screens/login_page.dart';
import 'package:api_image/screens/post_form_page.dart';
import 'package:api_image/screens/upload_page.dart';
import 'package:flutter/material.dart';
import '../repositories/post_repository.dart';
import '../models/post.dart';

class PostsPage extends StatefulWidget {
  final PostRepository repository;
  const PostsPage({super.key, required this.repository});

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  late Future<List<Post>> _futurePosts;

  @override
  void initState() {
    super.initState();
    _futurePosts = widget.repository.fetchPosts();
  }

  Future<void> _refresh() async {
    setState(() {
      _futurePosts = widget.repository.fetchPosts();
    });
    await _futurePosts;
  }

  void _openCreate() async {
    final created = await Navigator.push<Post?>(
      context,
      MaterialPageRoute(
          builder: (_) => PostFormPage(repository: widget.repository)),
    );
    if (created != null) {
      _refresh();
    }
  }

  void _openEdit(Post p) async {
    final updated = await Navigator.push<Post?>(
      context,
      MaterialPageRoute(
          builder: (_) =>
              PostFormPage(repository: widget.repository, existingPost: p)),
    );
    if (updated != null) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text(
          'Posts',
          style: TextStyle(
            // color: Colors.grey
          ),
          ),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const UploadPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const LoginPage())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreate,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Post>>(
        future: _futurePosts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final posts = snapshot.data!;
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.builder(
                itemCount: posts.length,
                itemBuilder: (context, i) {
                  final p = posts[i];
                  return Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _openEdit(p),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  p.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.grey),
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (c) => AlertDialog(
                                    title: const Text('Delete'),
                                    content:
                                        const Text('Delete this post?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(c, false),
                                          child: const Text('No')),
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(c, true),
                                          child: const Text('Yes')),
                                    ],
                                  ),
                                ) ??
                                false;
                            if (ok) {
                              try {
                                await widget.repository.deletePost(p.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Deleted')));
                                _refresh();
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Error: $e')));
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}

