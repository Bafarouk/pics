import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' show get;
import 'package:pics/src/model/image_model.dart';
import 'package:pics/src/widgets/image_list.dart';

class App extends StatefulWidget {
  @override
  createState() {
    return AppState();
  }
}

class AppState extends State<App> {
  int counter = 0;
  List<ImageModel> images = [];

  void fetchImage() async {
    try {
      counter++;
      final response = await get(
        Uri.parse('https://jsonplaceholder.typicode.com/photos/$counter'),
        headers: {'Accept': 'application/json'},
      );
      var imageModel = ImageModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );

      setState(() {
        images.add(imageModel);
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text("Let's see the images")),
        body: ImageList(images),
        floatingActionButton: FloatingActionButton(
          onPressed: fetchImage,
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}
