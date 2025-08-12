// lib/screens/post_form_page.dart
import 'package:flutter/material.dart';
import '../repositories/post_repository.dart';
import '../models/post.dart';

class PostFormPage extends StatefulWidget {
  final PostRepository repository;
  final Post? existingPost;
  const PostFormPage({super.key, required this.repository, this.existingPost});

  @override
  State<PostFormPage> createState() => _PostFormPageState();
}

class _PostFormPageState extends State<PostFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  bool _loading = false;

  @override
  void initState() {
    _titleCtrl = TextEditingController(text: widget.existingPost?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.existingPost?.body ?? '');
    super.initState();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (widget.existingPost == null) {
        final created = await widget.repository.createPost(_titleCtrl.text, _bodyCtrl.text);
        Navigator.pop(context, created);
      } else {
        final p = Post(
          id: widget.existingPost!.id,
          userId: widget.existingPost!.userId,
          title: _titleCtrl.text,
          body: _bodyCtrl.text,
        );
        final updated = await widget.repository.updatePost(p);
        Navigator.pop(context, updated);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingPost != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Post' : 'Create Post')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bodyCtrl,
                decoration: const InputDecoration(labelText: 'Body'),
                maxLines: 6,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(onPressed: _submit, child: Text(isEdit ? 'Save' : 'Create')),
            ],
          ),
        ),
      ),
    );
  }
}
