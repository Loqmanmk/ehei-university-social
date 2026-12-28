class ClassPost {
  const ClassPost({
    required this.id,
    required this.content,
    required this.createdAt,
    this.classGroupId,
    this.author,
    this.canDelete = false,
  });

  factory ClassPost.fromJson(Map<String, dynamic> json) {
    return ClassPost(
      id: _requiredString(json, 'id'),
      content: _requiredString(json, 'content'),
      createdAt: DateTime.parse(_requiredString(json, 'createdAt')).toLocal(),
      classGroupId: json['classGroupId'] as String?,
      author: json['author'] is Map<String, dynamic>
          ? ClassPostAuthor.fromJson(json['author'] as Map<String, dynamic>)
          : null,
      canDelete: json['canDelete'] as bool? ?? false,
    );
  }

  final String id;
  final String content;
  final DateTime createdAt;
  final String? classGroupId;
  final ClassPostAuthor? author;
  final bool canDelete;

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Missing or invalid $key');
    }
    return value;
  }
}

class ClassPostAuthor {
  const ClassPostAuthor({
    required this.id,
    this.firstName,
    this.lastName,
    this.role,
  });

  factory ClassPostAuthor.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Missing or invalid author id');
    }
    return ClassPostAuthor(
      id: id,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      role: json['role'] as String?,
    );
  }

  final String id;
  final String? firstName;
  final String? lastName;
  final String? role;

  String get displayName {
    final name = [
      firstName,
      lastName,
    ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
    return name.isEmpty ? 'Membre de la classe' : name;
  }
}
