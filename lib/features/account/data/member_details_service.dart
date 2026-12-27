import '../../../core/network/authenticated_api_client.dart';
import '../domain/member_details.dart';

abstract class MemberDetailsGateway {
  Future<MemberDetails> load();
  Future<MemberDetails> save(Map<String, String> changes);
}

class MemberDetailsService implements MemberDetailsGateway {
  const MemberDetailsService(this._client);

  static const _path = '/me/details';

  final AuthenticatedApiClient _client;

  @override
  Future<MemberDetails> load() async {
    return MemberDetails.fromJson(await _client.getJson(_path));
  }

  @override
  Future<MemberDetails> save(Map<String, String> changes) async {
    return MemberDetails.fromJson(
      await _client.patchJson(_path, body: changes),
    );
  }
}
