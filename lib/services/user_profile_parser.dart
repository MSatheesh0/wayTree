class UserProfileParser {
  static List<String> extractUserTags(Map<String, dynamic> profile) {
    final tags = <String>{};

    final role = (profile['role'] ?? '').toString().toLowerCase();
    final primaryGoal = (profile['primaryGoal'] ?? '').toString().toLowerCase();
    final company = (profile['company'] ?? '').toString().toLowerCase();
    final oneLiner = (profile['oneLiner'] ?? profile['bio'] ?? '').toString().toLowerCase();

    // 🔥 Universal role extraction
    final roleWords = role.split(RegExp(r'\s+'));
    tags.addAll(roleWords);

    // Role → Tag mappings
    if (role.contains('founder') || role.contains('ceo')) {
      tags.addAll(['founder', 'startup', 'fundraising']);
    } 
    if (role.contains('investor')) tags.add('investor');
    if (role.contains('developer')) tags.addAll(['developer', 'tech']);
    if (role.contains('designer')) tags.addAll(['design', 'ux']);

    // Primary goal → tag
    if (primaryGoal.isNotEmpty) tags.add(primaryGoal);

    // Company keywords
    if (company.contains('ai')) tags.add('ai');
    if (company.contains('saas')) tags.add('saas');
    if (company.contains('tech')) tags.add('tech');

    // One-liner / bio keywords
    if (oneLiner.contains('ai')) tags.add('ai');
    if (oneLiner.contains('saas')) tags.add('saas');
    if (oneLiner.contains('startup')) tags.add('startup');
    if (oneLiner.contains('developer')) tags.add('developer');
    if (oneLiner.contains('investor')) tags.add('investor');

    return tags.toList();
  }
}
