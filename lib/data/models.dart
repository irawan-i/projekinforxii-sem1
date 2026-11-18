typedef Json = Map<String, dynamic>;

int number(dynamic value) => value is int ? value : int.parse('$value');
bool flag(dynamic value) => value == true || value == 1 || value == '1';
DateTime timestamp(dynamic value) =>
    DateTime.parse('${value.toString().replaceFirst(' ', 'T')}Z').toLocal();

class Member {
  const Member({
    required this.id,
    required this.name,
    this.email = '',
    this.bio = '',
    this.role = 'member',
    this.suspended = false,
  });
  factory Member.fromJson(Json json) => Member(
    id: number(json['id']),
    name: json['name'],
    email: json['email'] ?? '',
    bio: json['bio'] ?? '',
    role: json['role'],
    suspended: flag(json['suspended']),
  );
  final int id;
  final String name, email, bio, role;
  final bool suspended;
  bool get isAdmin => role == 'admin';
  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((part) => part.substring(0, 1).toUpperCase())
      .join();
}

class Discussion {
  const Discussion({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.body,
    required this.tags,
    required this.createdAt,
    this.replyCount = 0,
    this.pinned = false,
    this.locked = false,
    this.replies = const [],
  });
  factory Discussion.fromJson(Json json) => Discussion(
    id: number(json['id']),
    authorId: number(json['author_id']),
    authorName: json['author_name'],
    title: json['title'],
    body: json['body'],
    tags: (json['tags'] as List).map((t) => DiscussionTag.fromJson(t)).toList(),
    createdAt: timestamp(json['created_at']),
    replyCount: number(json['reply_count']),
    pinned: flag(json['pinned']),
    locked: flag(json['locked']),
    replies: (json['replies'] as List? ?? [])
        .map((r) => Reply.fromJson(r))
        .toList(),
  );
  final int id, authorId, replyCount;
  final String authorName, title, body;
  final List<DiscussionTag> tags;
  final DateTime createdAt;
  final bool pinned, locked;
  final List<Reply> replies;
}

class DiscussionTag {
  const DiscussionTag(this.slug, this.kind);
  factory DiscussionTag.fromJson(Json json) =>
      DiscussionTag(json['slug'], json['kind']);
  final String slug, kind;
}

class Reply {
  const Reply({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.body,
    required this.stance,
    required this.createdAt,
  });
  factory Reply.fromJson(Json json) => Reply(
    id: number(json['id']),
    authorId: number(json['author_id']),
    authorName: json['author_name'],
    body: json['body'],
    stance: json['stance'],
    createdAt: timestamp(json['created_at']),
  );
  final int id, authorId;
  final String authorName, body, stance;
  final DateTime createdAt;
}

class ContentReport {
  ContentReport.fromJson(Json json)
    : id = number(json['id']),
      discussionId = json['discussion_id'] == null
          ? (json['reply_discussion_id'] == null
                ? null
                : number(json['reply_discussion_id']))
          : number(json['discussion_id']),
      replyId = json['reply_id'] == null ? null : number(json['reply_id']),
      reason = json['reason'],
      reporter = json['reporter_name'],
      content =
          json['discussion_title'] ?? json['reply_body'] ?? 'Content removed';
  final int id;
  final int? discussionId, replyId;
  final String reason, reporter, content;
}
