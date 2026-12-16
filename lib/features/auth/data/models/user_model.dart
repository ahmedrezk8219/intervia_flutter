import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel(
      {required super.userId, required super.fullName, required super.email});
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        userId: (json['userId'] ?? '').toString(),
        fullName: (json['fullName'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
      );
}
