class ClassComment {
  const ClassComment({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.author,
    this.canDelete = false,
  });

  factory ClassComment.fromJson(Map<String, dynamic> json) {
    final author = json['author'];
    if (author is! Map<String, dynamic>) {
      throw const FormatException('Missing or invalid comment author');
    }
    return ClassComment(
      id: _requiredString(json, 'id'),
      content: _requiredString(json, 'content'),
      createdAt: DateTime.parse(_requiredString(json, 'createdAt')).toLocal(),
      author: ClassPostCommentAuthor.fromJson(author),
      canDelete: json['canDelete'] as bool? ?? false,
    );
  }

  final String id;
  final String content;
  final DateTime createdAt;
  final ClassPostCommentAuthor author;
  final bool canDelete;

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Missing or invalid $key');
    }
    return value;
  }
}

class ClassPostCommentAuthor {
  const ClassPostCommentAuthor({
    required this.id,
    this.firstName,
    this.lastName,
  });

  factory ClassPostCommentAuthor.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Missing or invalid comment author id');
    }
    return ClassPostCommentAuthor(
      id: id,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
    );
  }

  final String id;
  final String? firstName;
  final String? lastName;

  String get displayName {
    final name = [
      firstName,
      lastName,
    ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
    return name.isEmpty ? 'Membre de la classe' : name;
  }
}
