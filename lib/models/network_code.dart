class NetworkCode {
  final String id;
  final String name;
  final String codeId;
  final String description;
  final List<String> keywords;
  final bool autoConnect;

  NetworkCode({
    required this.id,
    required this.name,
    required this.codeId,
    required this.description,
    required this.keywords,
    this.autoConnect = false,
  });

  NetworkCode copyWith({
    String? id,
    String? name,
    String? codeId,
    String? description,
    List<String>? keywords,
    bool? autoConnect,
  }) {
    return NetworkCode(
      id: id ?? this.id,
      name: name ?? this.name,
      codeId: codeId ?? this.codeId,
      description: description ?? this.description,
      keywords: keywords ?? this.keywords,
      autoConnect: autoConnect ?? this.autoConnect,
    );
  }
}
