class ProfileModel {
  final int id;
  final String name;
  final String email;
  final String bio;

  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.bio,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      bio: json['bio'] ?? '', // Handle jika bio null
    );
  }
}
