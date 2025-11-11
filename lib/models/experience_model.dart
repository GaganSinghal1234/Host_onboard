class ExperienceModel {
  final int id;
  final String name;
  final String imageUrl;

  ExperienceModel({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  factory ExperienceModel.fromJson(Map<String, dynamic> json) {
    final raw = json['image_url'] as String? ?? '';
    return ExperienceModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      imageUrl: Uri.encodeFull(raw),
    );
  }
}
