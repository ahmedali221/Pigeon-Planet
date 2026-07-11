import '../support_contact_model.dart';

abstract class SupportRemoteDataSource {
  Future<SupportContactModel> fetchContact();
  Future<void> sendMessage(String body);
}
