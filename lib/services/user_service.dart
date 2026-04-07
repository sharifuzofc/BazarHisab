import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';

class UserService {
  static const String _boxName = 'user_profile';

  Future<Box<UserModel>> get _box async =>
      await Hive.openBox<UserModel>(_boxName);

  Future<UserModel?> getLocalUser() async {
    final box = await _box;
    if (box.isEmpty) return null;
    return box.values.first;
  }

  Future<void> saveUser({
    required String id,
    required String email,
    String displayName = '',
    String? photoUrl,
    String? accountCreatedAt,
  }) async {
    final box = await _box;
    final existing = box.values.isNotEmpty ? box.values.first : null;
    final createdAt = accountCreatedAt ??
        existing?.accountCreatedAt ??
        DateTime.now().toIso8601String();
    final user = UserModel(
      id: id,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      accountCreatedAt: createdAt,
    );
    await box.clear();
    await box.put('current', user);
  }

  Future<void> clearUser() async {
    final box = await _box;
    await box.clear();
  }
}
