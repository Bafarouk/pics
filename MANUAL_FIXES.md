# Manual Fixes

This file contains corrected code you can copy manually into the app. The existing application source files were not modified.

## lib/main.dart

```dart
import 'package:flutter/material.dart';

import 'src/app.dart';

void main() {
  runApp(const App());
}
```

## lib/src/model/image_model.dart

```dart
class ImageModel {
  final int id;
  final String url;
  final String title;

  const ImageModel(this.id, this.url, this.title);

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final url = json['url'];
    final title = json['title'];

    if (id is! int || url is! String || title is! String) {
      throw const FormatException('Invalid image payload');
    }

    return ImageModel(id, url, title);
  }
}
```

## lib/src/widgets/image_list.dart

```dart
import 'package:flutter/material.dart';

import 'package:pics/src/model/image_model.dart';

class ImageList extends StatelessWidget {
  final List<ImageModel> images;

  const ImageList(this.images, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: images.length,
      itemBuilder: (context, index) {
        return _buildImage(images[index]);
      },
    );
  }

  Widget _buildImage(ImageModel image) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blueAccent),
      ),
      margin: const EdgeInsets.all(20.0),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Image.network(
              image.url,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.broken_image, size: 50);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(image.title),
          ),
        ],
      ),
    );
  }
}
```

## lib/src/app.dart

```dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pics/src/model/image_model.dart';
import 'package:pics/src/widgets/image_list.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => AppState();
}

class AppState extends State<App> {
  int counter = 0;
  final List<ImageModel> images = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchImage() async {
    if (isLoading) {
      return;
    }

    final nextId = counter + 1;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/photos/$nextId'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Request failed with status: ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Unexpected response payload');
      }

      final imageModel = ImageModel.fromJson(decoded);

      if (!mounted) {
        return;
      }

      setState(() {
        counter = nextId;
        images.add(imageModel);
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        errorMessage = 'Unable to load image. Please try again.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load image. Please try again.'),
        ),
      );
    } finally {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text("Let's see the images")),
        body: Column(
          children: [
            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            Expanded(child: ImageList(images)),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: isLoading ? null : fetchImage,
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add),
        ),
      ),
    );
  }
}
```

## Optional Next Step

If you want a cleaner architecture after the fixes above, move the HTTP request and JSON parsing into a small service class and keep `AppState` focused on UI state only.
