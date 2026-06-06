// models/flat_model.dart

class FlatModel {
  final String id;
  final String name;
  final String code;
  final int membersCount;
  final String? createdAt;

  const FlatModel({
    required this.id,
    required this.name,
    required this.code,
    required this.membersCount,
    this.createdAt,
  });

  factory FlatModel.fromJson(Map<String, dynamic> json) => FlatModel(
        id: json['id'] as String,
        name: json['name'] as String,
        code: json['code'] as String,
        membersCount: (json['members_count'] as num?)?.toInt() ?? 0,
        createdAt: json['created_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'members_count': membersCount,
      };
}

class FlatMember {
  final String id;
  final String name;
  final String email;

  const FlatMember({
    required this.id,
    required this.name,
    required this.email,
  });

  factory FlatMember.fromJson(Map<String, dynamic> json) => FlatMember(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
      );
}

