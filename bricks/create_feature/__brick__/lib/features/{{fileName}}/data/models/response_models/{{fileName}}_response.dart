class {{className}}Response {
  final String id;
  final String name;
  final String description;
  final bool success;

  {{className}}Response({
    required this.id,
    required this.name,
    required this.description,
    required this.success,
  });

  factory {{className}}Response.fromJson(Map<String, dynamic> json) {
    return {{className}}Response(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      success: json['success'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'success': success,
    };
  }
}
