import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 4)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String email;

  @HiveField(2)
  String displayName;

  @HiveField(3)
  String? photoUrl;

  @HiveField(4)
  String accountCreatedAt; // ISO8601

  UserModel({
    required this.id,
    required this.email,
    this.displayName = '',
    this.photoUrl,
    required this.accountCreatedAt,
  });
}
