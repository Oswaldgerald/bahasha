import '../../../core/network/authenticated_api_client.dart';
import '../domain/contact_profile.dart';

abstract class ContactProfileGateway {
  Future<ContactProfile> load();

  /// Saves [changes]; a new email also needs the member's [currentPassword].
  Future<ContactProfile> save(
    Map<String, String> changes, {
    String? currentPassword,
  });
}

class ContactProfileService implements ContactProfileGateway {
  const ContactProfileService(this._client);

  static const _path = '/me';

  final AuthenticatedApiClient _client;

  @override
  Future<ContactProfile> load() async {
    return ContactProfile.fromJson(await _client.getJson(_path));
  }

  @override
  Future<ContactProfile> save(
    Map<String, String> changes, {
    String? currentPassword,
  }) async {
    return ContactProfile.fromJson(
      await _client.patchJson(
        _path,
        body: {
          ...changes,
          if (currentPassword != null) 'current_password': currentPassword,
        },
      ),
    );
  }
}
