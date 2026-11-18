import 'models.dart';

abstract class ForumRepository {
  Future<Member> login(String email, String password);
  Future<Member> register(String name, String email, String password);
  Future<void> logout();
  Future<Member> profile(int id);
  Future<Member> updateProfile(String name, String bio);
  Future<List<Discussion>> discussions();
  Future<Discussion> discussion(int id);
  Future<int> createDiscussion(String title, String body, List<String> tags);
  Future<void> updateTags(int id, List<String> tags);
  Future<void> reply(int id, String body, String stance);
  Future<void> report(String type, int id, String reason);
  Future<void> moderate(int id, {bool? locked, bool? pinned});
  Future<void> deleteDiscussion(int id);
  Future<void> deleteReply(int id);
  Future<List<ContentReport>> reports();
  Future<void> resolveReport(int id);
  Future<List<Member>> members();
  Future<void> suspend(int id, bool suspended);
}

class ApiException implements Exception {
  const ApiException(this.message, [this.status = 0]);
  final String message;
  final int status;
  @override
  String toString() => message;
}
