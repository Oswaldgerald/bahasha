import 'package:bahasha/core/storage/token_storage.dart';

class MemoryTokenStorage implements TokenStorage {
  StoredTokens? tokens;
  String id = '4da812e9-f953-4db0-b331-b8128ccbb42f';

  @override
  Future<void> clearTokens() async => tokens = null;

  @override
  Future<String> installationId() async => id;

  @override
  Future<StoredTokens?> readTokens() async => tokens;

  @override
  Future<void> saveTokens(StoredTokens value) async => tokens = value;
}
