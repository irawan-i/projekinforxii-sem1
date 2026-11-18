import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'forum_repository.dart';
import 'models.dart';

/// Uses Dart's cross-platform HTTP client; no platform-specific auth plugins.
/// Session tokens are kept in memory and are never written to plain-text storage.
class ApiRepository implements ForumRepository {
  ApiRepository(this.baseUrl);
  final String baseUrl;
  String? _token;

  Future<dynamic> _request(String method, String path, [Json? body]) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.openUrl(
        method,
        Uri.parse('${baseUrl.replaceFirst(RegExp(r'/$'), '')}$path'),
      );
      request.headers.contentType = ContentType.json;
      if (_token != null) {
        request.headers.set('Authorization', 'Bearer $_token');
      }
      if (body != null) request.write(jsonEncode(body));
      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      final text = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 15));
      final data = jsonDecode(text);
      if (response.statusCode >= 400) {
        throw ApiException(
          data is Map ? data['error'] ?? 'Request failed.' : 'Request failed.',
          response.statusCode,
        );
      }
      return data;
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        'The server returned an invalid response. Check the API address.',
      );
    } on SocketException {
      throw const ApiException(
        'Cannot reach the club server. Check your connection and make sure the PHP server is running.',
      );
    } on HttpException {
      throw const ApiException(
        'Cannot reach the club server. Check your connection and make sure the PHP server is running.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Cannot reach the club server. Check your connection and make sure the PHP server is running.',
      );
    } catch (_) {
      throw const ApiException(
        'Cannot reach the club server. Check your connection and make sure the PHP server is running.',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<Member> _auth(String path, Json data) async {
    final result = await _request('POST', path, data);
    _token = result['token'];
    return Member.fromJson(result['user']);
  }

  @override
  Future<Member> login(String email, String password) =>
      _auth('/auth/login', {'email': email, 'password': password});
  @override
  Future<Member> register(String name, String email, String password) => _auth(
    '/auth/register',
    {'name': name, 'email': email, 'password': password},
  );
  @override
  Future<void> logout() async {
    await _request('POST', '/auth/logout');
    _token = null;
  }

  @override
  Future<Member> profile(int id) async =>
      Member.fromJson(await _request('GET', '/users/$id'));
  @override
  Future<Member> updateProfile(String name, String bio) async =>
      Member.fromJson(
        await _request('PATCH', '/me', {'name': name, 'bio': bio}),
      );
  @override
  Future<List<Discussion>> discussions() async =>
      (await _request('GET', '/discussions') as List)
          .map((d) => Discussion.fromJson(d))
          .toList();
  @override
  Future<Discussion> discussion(int id) async =>
      Discussion.fromJson(await _request('GET', '/discussions/$id'));
  @override
  Future<int> createDiscussion(
    String title,
    String body,
    List<String> tags,
  ) async => number(
    (await _request('POST', '/discussions', {
      'title': title,
      'body': body,
      'tags': tags,
    }))['id'],
  );

  @override
  Future<void> updateTags(int id, List<String> tags) async {
    await _request('PUT', '/discussions/$id/tags', {'tags': tags});
  }

  @override
  Future<void> reply(int id, String body, String stance) async {
    await _request('POST', '/discussions/$id/replies', {
      'body': body,
      'stance': stance,
    });
  }

  @override
  Future<void> report(String type, int id, String reason) async {
    await _request('POST', '/reports', {
      'type': type,
      'id': id,
      'reason': reason,
    });
  }

  @override
  Future<void> moderate(int id, {bool? locked, bool? pinned}) async {
    await _request('PATCH', '/discussions/$id', {
      'locked': ?locked,
      'pinned': ?pinned,
    });
  }

  @override
  Future<void> deleteDiscussion(int id) async {
    await _request('DELETE', '/discussions/$id');
  }

  @override
  Future<void> deleteReply(int id) async {
    await _request('DELETE', '/replies/$id');
  }

  @override
  Future<List<ContentReport>> reports() async =>
      (await _request('GET', '/admin/reports') as List)
          .map((r) => ContentReport.fromJson(r))
          .toList();
  @override
  Future<void> resolveReport(int id) async {
    await _request('PATCH', '/admin/reports/$id');
  }

  @override
  Future<List<Member>> members() async =>
      (await _request('GET', '/admin/users') as List)
          .map((m) => Member.fromJson(m))
          .toList();
  @override
  Future<void> suspend(int id, bool suspended) async {
    await _request('PATCH', '/admin/users/$id', {'suspended': suspended});
  }
}
