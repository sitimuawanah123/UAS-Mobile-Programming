class UserModel {
  final int id;
  final String username;

  UserModel({required this.id, required this.username});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
    );
  }
}