part of 'local_storage.dart';

abstract interface class IUserCache {
  Future<void> cacheUserModel(Map<String, dynamic> user);
  Map<String, dynamic>? getCachedUserModel();
  Future<void> updateCachedUserModel(Map<String, dynamic> user);
  Future<void> clearUserModel();
}
