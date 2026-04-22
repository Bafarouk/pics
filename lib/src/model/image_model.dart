class ImageModel {
  int id;
  String url;
  String title;

  ImageModel(this.id, this.url, this.title);

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    return ImageModel(json['id'], json['url'], json['title']);
  }
}
