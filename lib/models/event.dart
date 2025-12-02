class Event {
  final String id;
  final String name;
  final String description;
  final DateTime dateTime;
  final String location;
  final String? imageUrl;
  final bool isJoined;

  // Media
  final List<String> photos; // List of photo URLs
  final List<String> videos; // List of video URLs

  // Relevance data
  final String? matchReason; // Why this event is relevant
  final String? matchLevel; // "High match", "Medium match", or percentage
  final int? matchPercentage; // 0-100
  final bool isPrimaryRecommendation; // Top curated vs "other circles"
  final bool isDismissed; // User marked "Not interested"

  // 🔥 New fields
  final List<String> tags;      // Tags added by creator
  final List<String> userTags;  // Tags added by user

  Event({
    required this.id,
    required this.name,
    required this.description,
    required this.dateTime,
    required this.location,
    this.imageUrl,
    this.isJoined = false,
    this.photos = const [],
    this.videos = const [],
    this.matchReason,
    this.matchLevel,
    this.matchPercentage,
    this.isPrimaryRecommendation = false,
    this.isDismissed = false,

    // New fields (with default empty lists)
    this.tags = const [],
    this.userTags = const [],
  });

  Event copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? dateTime,
    String? location,
    String? imageUrl,
    bool? isJoined,
    List<String>? photos,
    List<String>? videos,
    String? matchReason,
    String? matchLevel,
    int? matchPercentage,
    bool? isPrimaryRecommendation,
    bool? isDismissed,

    // New fields in copyWith
    List<String>? tags,
    List<String>? userTags,
  }) {
    return Event(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      isJoined: isJoined ?? this.isJoined,
      photos: photos ?? this.photos,
      videos: videos ?? this.videos,
      matchReason: matchReason ?? this.matchReason,
      matchLevel: matchLevel ?? this.matchLevel,
      matchPercentage: matchPercentage ?? this.matchPercentage,
      isPrimaryRecommendation:
          isPrimaryRecommendation ?? this.isPrimaryRecommendation,
      isDismissed: isDismissed ?? this.isDismissed,

      // New fields returned
      tags: tags ?? this.tags,
      userTags: userTags ?? this.userTags,
    );
  }
}

class EventCircle {
  final String id;
  final String eventId;
  final String eventName;
  final DateTime joinedAt;
  final List<String> memberIds;

  EventCircle({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.joinedAt,
    this.memberIds = const [],
  });
}
