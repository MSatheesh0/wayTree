import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/event.dart';
import 'user_profile_parser.dart';
import 'recommendation_engine.dart';

class EventLoader {
  static Future<List<Event>> loadEventsForUser({
    required Map<String, dynamic> profile,
    required List<dynamic> goals,
    required List<dynamic> connections,
  }) async {
    final raw = await rootBundle.loadString('assets/events/events.json');
    final List<dynamic> jsonList = jsonDecode(raw);

    final userTags = UserProfileParser.extractUserTags(profile);
    final goalTags = goals.expand((g) => g["tags"]).cast<String>().toList();
    final goalDescription = goals.isNotEmpty ? goals.first["description"] ?? "" : "";
    final profession = profile["profession"] ?? "";

    return jsonList.map((data) {
      final eventTags = (data["tags"] as List).map((t) => t.toString()).toList();

      final rec = RecommendationEngine.calculate(
        eventTags: eventTags,
        userTags: userTags,
        goalTags: goalTags,
        goalDescription: goalDescription,
        profession: profession,
      );

      return Event(
        id: data["id"],
        name: data["name"],
        description: data["description"],
        dateTime: DateTime.parse(data["dateTime"]),
        location: data["location"]["name"],
        imageUrl: data["imageUrl"],
        tags: eventTags,
        photos: List<String>.from(data["photos"]),
        videos: List<String>.from(data["videos"]),
        matchReason: rec["matchReason"],
        matchLevel: rec["matchLevel"],
        matchPercentage: rec["matchPercentage"],
        isPrimaryRecommendation: rec["isPrimaryRecommendation"],
      );
    }).toList()
      ..sort((a, b) => (b.matchPercentage ?? 0).compareTo(a.matchPercentage ?? 0));
  }
}
