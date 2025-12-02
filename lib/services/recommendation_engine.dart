import 'package:flutter/foundation.dart'; // required for debugPrint

class RecommendationEngine {
  static Map<String, dynamic> calculate({
    required List<String> eventTags,
    required List<String> userTags,
    required List<String> goalTags,
    required String goalDescription,
    required String profession,
  }) {
    final ev = eventTags.map((e) => e.toLowerCase()).toSet();
    final u = userTags.map((e) => e.toLowerCase()).toSet();
    final g = goalTags.map((e) => e.toLowerCase()).toSet();
    final desc = goalDescription.toLowerCase();
    final prof = profession.toLowerCase();

    final goalMatches = ev.intersection(g).length;
    final profileMatches = ev.intersection(u).length;

    // Add points for keywords in goal description
    int descBonus = 0;
    for (final tag in ev) {
      if (desc.contains(tag)) descBonus += 10;
    }

    // Add small bonus if profession matches tags
    int profBonus = 0;
    for (final tag in ev) {
      if (prof.contains(tag)) profBonus += 5;
    }

    int score = (goalMatches * 30) + (profileMatches * 25) + descBonus + profBonus;
    if (score > 100) score = 100;

    final matchLevel = score >= 70 ? 'High' : score >= 40 ? 'Medium' : 'Low';
    final isPrimary = score >= 70;

    debugPrint('--- RecommendationEngine Debug ---');
    debugPrint('eventTags: $eventTags');
    debugPrint('userTags: $userTags');
    debugPrint('goalTags: $goalTags');
    debugPrint('goalDescription: $goalDescription');
    debugPrint('profession: $profession');
    debugPrint('score: $score, matchLevel: $matchLevel, isPrimary: $isPrimary');
    debugPrint('----------------------------------');

    return {
      "matchPercentage": score,
      "matchLevel": matchLevel,
      "matchReason": "Matched: goals($goalMatches), profile($profileMatches), desc bonus($descBonus), prof bonus($profBonus)",
      "isPrimaryRecommendation": isPrimary,
    };
  }
}
