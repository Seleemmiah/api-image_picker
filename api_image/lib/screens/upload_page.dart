// lib/screens/upload_page.dart
// import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});
  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final ImagePicker _picker = ImagePicker();
  double _progress = 0.0;
  String? _result;

  Future<void> _pickAndUpload() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final dio = Dio(BaseOptions(baseUrl: 'https://httpbin.org')); // demo endpoint
    final fileName = basename(file.path);
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
      'description': 'Test upload from Flutter',
    });

    try {
      _result = null;
      setState(() => _progress = 0);
      final response = await dio.post('/post', data: formData, onSendProgress: (sent, total) {
        setState(() {
          _progress = total > 0 ? (sent / total) : 0;
        });
      });
      setState(() {
        _result = 'Upload response: ${response.statusCode}';
      });
    } catch (e) {
      setState(() {
        _result = 'Upload error: $e';
      });
    } finally {
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload (Dio)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(onPressed: _pickAndUpload, child: const Text('Pick image & upload')),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: _progress),
            const SizedBox(height: 8),
            Text(_result ?? 'No upload yet'),
          ],
        ),
      ),
    );
  }
}
