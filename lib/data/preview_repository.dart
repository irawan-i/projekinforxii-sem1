import 'forum_repository.dart';
import 'models.dart';

/// Explicit, in-memory preview. Never substitutes for a failed live connection.
class PreviewRepository implements ForumRepository {
  PreviewRepository() {
    _members[1] = const Member(
      id: 1,
      name: 'Alex Morgan',
      email: 'alex@example.test',
      bio:
          'Interested in education, technology, and finding the question behind the question.',
      role: 'admin',
    );
    _members[2] = const Member(
      id: 2,
      name: 'Sam Rivera',
      bio: 'Always open to a different perspective.',
    );
    _members[3] = const Member(
      id: 3,
      name: 'Jamie Chen',
      bio: 'Better arguments begin with better evidence.',
    );
    _discussions.addAll([
      {
        'id': 1,
        'author_id': 1,
        'author_name': 'Alex Morgan',
        'title': 'A good debate starts with how we listen.',
        'body':
            'Welcome to Common Ground. Make a clear case, link to evidence when you can, and stay curious about the other side. Challenge ideas, never people. What makes a discussion worth having?',
        'tags': [
          {'slug': 'club-news', 'kind': 'topic'},
          {'slug': 'english', 'kind': 'language'},
        ],
        'created_at': '2026-11-10 08:00:00',
        'pinned': true,
        'locked': false,
      },
      {
        'id': 2,
        'author_id': 2,
        'author_name': 'Sam Rivera',
        'title': 'Should schools replace homework with independent projects?',
        'body':
            'Independent projects could give students more room to explore their interests. But would they give everyone the same opportunities? Let’s weigh creativity, access to resources, and what meaningful learning looks like.',
        'tags': [
          {'slug': 'school-life', 'kind': 'topic'},
          {'slug': 'english', 'kind': 'language'},
          {'slug': 'b-indo', 'kind': 'language'},
        ],
        'created_at': '2026-11-10 09:30:00',
        'pinned': false,
        'locked': false,
      },
      {
        'id': 3,
        'author_id': 3,
        'author_name': 'Jamie Chen',
        'title': 'Does AI belong in the classroom?',
        'body':
            'AI can explain difficult ideas, but it can also make it easy to skip the thinking. Where should schools draw the line between useful assistance and replacing a student’s own work?',
        'tags': [
          {'slug': 'technology', 'kind': 'topic'},
          {'slug': 'english', 'kind': 'language'},
        ],
        'created_at': '2026-11-09 13:00:00',
        'pinned': false,
        'locked': false,
      },
      {
        'id': 4,
        'author_id': 2,
        'author_name': 'Sam Rivera',
        'title': 'Can individual choices meaningfully address climate change?',
        'body':
            'Some argue that everyday decisions add up. Others say policy and industry must lead. Are these positions in conflict, or do we need both?',
        'tags': [
          {'slug': 'environment', 'kind': 'topic'},
          {'slug': 'english', 'kind': 'language'},
        ],
        'created_at': '2026-11-08 13:00:00',
        'pinned': false,
        'locked': false,
      },
    ]);
    _replies.addAll([
      {
        'id': 1,
        'discussion_id': 2,
        'author_id': 3,
        'author_name': 'Jamie Chen',
        'body':
            'Projects could help us connect subjects. A local water-quality study uses science, statistics, and writing together. Schools would need to provide materials so that access is fair.',
        'stance': 'For',
        'created_at': '2026-11-10 10:00:00',
      },
      {
        'id': 2,
        'discussion_id': 2,
        'author_id': 1,
        'author_name': 'Alex Morgan',
        'body':
            'Would a combination work better? Short practice tasks could build foundational skills, while projects give us room to use them.',
        'stance': 'Exploring',
        'created_at': '2026-11-10 11:00:00',
      },
    ]);
  }
  final _members = <int, Member>{};
  final _discussions = <Json>[];
  final _replies = <Json>[];
  final _reports = <Json>[];
  int _nextDiscussion = 5, _nextReply = 3, _nextReport = 1;
  Member get member => _members[1]!;
  String get _now => DateTime.now()
      .toUtc()
      .toIso8601String()
      .split('.')
      .first
      .replaceFirst('T', ' ');
  Json _find(int id) => _discussions.firstWhere(
    (d) => d['id'] == id,
    orElse: () =>
        throw const ApiException('This discussion no longer exists.', 404),
  );
  Discussion _parse(Json d) => Discussion.fromJson({
    ...d,
    'reply_count': _replies.where((r) => r['discussion_id'] == d['id']).length,
    'replies': _replies.where((r) => r['discussion_id'] == d['id']).toList(),
  });
  @override
  Future<Member> login(String email, String password) async => member;
  @override
  Future<Member> register(String name, String email, String password) async {
    throw const ApiException(
      'Account registration is available when connected to your PHP/MySQL server.',
    );
  }

  @override
  Future<void> logout() async {}
  @override
  Future<Member> profile(int id) async => _members[id]!;
  @override
  Future<Member> updateProfile(String name, String bio) async {
    _members[1] = Member(
      id: 1,
      name: name,
      bio: bio,
      email: member.email,
      role: member.role,
    );
    for (final d in [..._discussions, ..._replies]) {
      if (d['author_id'] == 1) d['author_name'] = name;
    }
    return member;
  }

  @override
  Future<List<Discussion>> discussions() async {
    final result = _discussions.map(_parse).toList();
    result.sort(
      (a, b) => a.pinned != b.pinned
          ? (a.pinned ? -1 : 1)
          : b.createdAt.compareTo(a.createdAt),
    );
    return result;
  }

  @override
  Future<Discussion> discussion(int id) async => _parse(_find(id));
  @override
  Future<int> createDiscussion(
    String title,
    String body,
    List<String> tags,
  ) async {
    final id = _nextDiscussion++;
    _discussions.add({
      'id': id,
      'author_id': 1,
      'author_name': member.name,
      'title': title,
      'body': body,
      'tags': _tagObjects(tags),
      'created_at': _now,
      'pinned': false,
      'locked': false,
    });
    return id;
  }

  List<Json> _tagObjects(List<String> tags) => tags
      .map(
        (s) => <String, dynamic>{
          'slug': s,
          'kind': ['english', 'b-indo'].contains(s) ? 'language' : 'topic',
        },
      )
      .toList();
  @override
  Future<void> updateTags(int id, List<String> tags) async {
    _find(id)['tags'] = _tagObjects(tags);
  }

  @override
  Future<void> reply(int id, String body, String stance) async {
    if (flag(_find(id)['locked'])) {
      throw const ApiException('This discussion is closed.');
    }
    _replies.add({
      'id': _nextReply++,
      'discussion_id': id,
      'author_id': 1,
      'author_name': member.name,
      'body': body,
      'stance': stance,
      'created_at': _now,
    });
  }

  @override
  Future<void> report(String type, int id, String reason) async {
    final reply = type == 'reply'
        ? _replies.firstWhere((r) => r['id'] == id)
        : null;
    _reports.add({
      'id': _nextReport++,
      'discussion_id': type == 'discussion' ? id : null,
      'reply_id': reply?['id'],
      'reply_discussion_id': reply?['discussion_id'],
      'reason': reason,
      'reporter_name': member.name,
      'discussion_title': type == 'discussion' ? _find(id)['title'] : null,
      'reply_body': reply?['body'],
    });
  }

  @override
  Future<void> moderate(int id, {bool? locked, bool? pinned}) async {
    final d = _find(id);
    if (locked != null) d['locked'] = locked;
    if (pinned != null) d['pinned'] = pinned;
  }

  @override
  Future<void> deleteDiscussion(int id) async {
    _discussions.removeWhere((d) => d['id'] == id);
    _replies.removeWhere((r) => r['discussion_id'] == id);
  }

  @override
  Future<void> deleteReply(int id) async {
    _replies.removeWhere((r) => r['id'] == id);
  }

  @override
  Future<List<ContentReport>> reports() async =>
      _reports.map(ContentReport.fromJson).toList();
  @override
  Future<void> resolveReport(int id) async {
    _reports.removeWhere((r) => r['id'] == id);
  }

  @override
  Future<List<Member>> members() async => _members.values.toList();
  @override
  Future<void> suspend(int id, bool suspended) async {
    final m = _members[id]!;
    if (m.isAdmin) {
      throw const ApiException(
        'Administrator accounts cannot be suspended here.',
      );
    }
    _members[id] = Member(
      id: id,
      name: m.name,
      email: m.email,
      bio: m.bio,
      role: m.role,
      suspended: suspended,
    );
  }
}
