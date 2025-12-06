

class Group {
  final String id;
  final String name;
  final String ownerUserId;

  Group({
    required this.id,
    required this.name,
    required this.ownerUserId,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      ownerUserId: json['ownerUserId']?.toString() ?? '',
    );
  }
}