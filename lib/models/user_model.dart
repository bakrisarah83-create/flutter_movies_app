class UserModel {
  final String name;
  final String? avatarUrl;
  final int? avatarId;

  UserModel({required this.name, this.avatarUrl, this.avatarId});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] ?? '',
      avatarUrl: json['avatarUrl'],
      avatarId: json['avatarId'] != null ? int.tryParse(json['avatarId'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'avatarUrl': avatarUrl,
      'avatarId': avatarId,
    };
  }
}
