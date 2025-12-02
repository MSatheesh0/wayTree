import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/event.dart';
import '../utils/theme.dart';

// NEW IMPORTS FOR RECOMMENDATION SYSTEM
import '../services/event_loader.dart';
import '../services/recommendation_engine.dart';
import '../services/user_profile_parser.dart';

// SCREENS
import 'event_details_screen.dart';
import 'event_assistant_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  List<Event> _events = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  /// 🔥 Load events dynamically based on logged-in user
  Future<void> _loadEvents() async {
    setState(() => _loading = true);

    Map<String, dynamic>? profile;
    List<dynamic> goals = [];
    List<dynamic> connections = [];

    try {
      // ----- Option A: fetch logged-in profile (preferred) -----
      // Replace this block with your real auth service call.
      // Example: profile = await AuthService.instance.fetchProfile();
      // goals = await GoalsService.instance.fetchUserGoals(profile['id']);
      // connections = await ConnectionService.instance.fetchUserConnections(profile['id']);
      //
      // If you already have a provider or auth object, use it here.
      //
      profile = await _fetchProfileFromAuthService(); // implement this wrapper as shown below

    } catch (e) {
      debugPrint('Auth fetch failed: $e — falling back to local DB');
    }

    // ----- Option B: Fallback to local db.json (for offline/testing) -----
    if (profile == null) {
      try {
        final raw = await rootBundle.loadString('assets/data/db.json');
        final Map<String, dynamic> db = jsonDecode(raw);
        // pick the first user for testing
        profile = db['users'] != null && db['users'].isNotEmpty ? Map<String, dynamic>.from(db['users'][0]) : null;
        goals = db['goals'] ?? [];
        // filter connections belonging to this user if needed, otherwise take all
        connections = db['connections'] ?? [];
      } catch (err) {
        debugPrint('Local DB fallback failed: $err');
      }
    }

    if (profile == null) {
      debugPrint('No profile found; aborting event load.');
      setState(() => _loading = false);
      return;
    }

    // DEBUG: show extracted user tags so you can verify it's per-user
    final userTags = UserProfileParser.extractUserTags(profile);
    debugPrint('UserProfile loaded for ${profile['name'] ?? profile['email']}: tags=$userTags');

    // Load events and score them per this specific user
    final loadedEvents = await EventLoader.loadEventsForUser(
      profile: profile,
      goals: goals,
      connections: connections,
    );

    // DEBUG: print recommended event names and match %
    final recommended = loadedEvents.where((e) => e.isPrimaryRecommendation).toList();
    debugPrint('Recommended (${recommended.length}) for user ${profile['name'] ?? profile['email']}:');
    for (final e in recommended) {
      debugPrint(' - ${e.name} -> ${e.matchPercentage}% (${e.matchLevel})');
    }

    setState(() {
      _events = loadedEvents.where((e) => !e.isDismissed).toList();
      _loading = false;
    });
  }

  void _dismissEvent(Event event) {
    setState(() {
      _events = _events
          .map((e) => e.id == event.id ? e.copyWith(isDismissed: true) : e)
          .where((e) => !e.isDismissed)
          .toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Event dismissed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _events.add(event));
          },
        ),
      ),
    );
  }

  // Example wrapper (implement to match your auth system)
  Future<Map<String, dynamic>?> _fetchProfileFromAuthService() async {
    try {
      // Replace with your actual auth client call
      // final profileModel = await AuthService.instance.getProfile();
      // return profileModel.toMap();
      return null; // fallback to local db if not implemented
    } catch (e) {
      debugPrint('Auth service error: $e');
      return null;
    }
  }

  void _joinEventCircle(Event event) {
    setState(() {
      _events = _events.map((e) {
        if (e.id == event.id) return e.copyWith(isJoined: true);
        return e;
      }).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Joined ${event.name} circle!'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _openEventAssistant(Event event) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventAssistantScreen(event: event)),
    );
  }

  void _viewEventDetails(Event event) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventDetailsScreen(event: event)),
    );

    if (changed == true) _loadEvents();
  }

  @override
  Widget build(BuildContext context) {
 final primaryEvents = _events.where((e) => e.isPrimaryRecommendation).toList();


    final otherEvents =
        _events.where((e) => !e.isPrimaryRecommendation).toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Event Circles',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _events.isEmpty
              ? _buildEmptyState()
              : _buildList(primaryEvents, otherEvents),
    );
  }

  Widget _buildList(List<Event> primary, List<Event> others) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      children: [
        Text(
          'Recommended for you',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          'Based on your profile, goals & interests',
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingMd),

        // Primary recommendations
        ...primary.map(_buildEventCard),

        if (others.isNotEmpty) ...[
          const SizedBox(height: AppConstants.spacingLg),
          Text(
            'Other circles to explore',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          ...others.map(_buildEventCard),
        ]
      ],
    );
  }

  Widget _buildEventCard(Event event) {
    final dateFormat = DateFormat('MMM dd');
    final days = event.dateTime.difference(DateTime.now()).inDays;

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: Colors.grey[300]!),
      ),
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TITLE + MATCH %
          Row(
            children: [
              Expanded(
                child: Text(
                  event.name,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary),
                ),
              ),
              if (event.matchPercentage != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getMatchColor(event.matchPercentage!)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: _getMatchColor(event.matchPercentage!)
                          .withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    '${event.matchPercentage}%',
                    style: TextStyle(
                      color: _getMatchColor(event.matchPercentage!),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),

          /// Date
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 12),
              const SizedBox(width: 4),
              Text(
                days == 0
                    ? "Today"
                    : days == 1
                        ? "Tomorrow"
                        : "${dateFormat.format(event.dateTime)} • In $days days",
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              )
            ],
          ),

          const SizedBox(height: 12),

          /// WHY MATCH (matchReason)
          if (event.matchReason != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Icon(Icons.stars_rounded,
                      size: 18, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      event.matchReason!,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),

          /// LOCATION
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  event.location,
                  style:
                      TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// JOIN / DISMISS BUTTONS
          event.isJoined
              ? _buildJoinedBadge()
              : _buildJoinButtons(event),

          const SizedBox(height: 10),

          /// DETAILS + ASSISTANT
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _viewEventDetails(event),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.info_outline, size: 16),
                      SizedBox(width: 6),
                      Text('View Details'),
                    ],
                  ),
                ),
              ),
              Container(width: 1, height: 16, color: Colors.grey[300]),
              Expanded(
                child: InkWell(
                  onTap: () => _openEventAssistant(event),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.chat_bubble_outline, size: 16),
                      SizedBox(width: 6),
                      Text('Ask Assistant'),
                    ],
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJoinedBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.check_circle, color: AppTheme.successColor),
          SizedBox(width: 8),
          Text(
            'Joined',
            style: TextStyle(
              color: AppTheme.successColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinButtons(Event event) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => _joinEventCircle(event),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text('Join Circle'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextButton(
            onPressed: () => _dismissEvent(event),
            child: const Text("Not interested"),
          ),
        ),
      ],
    );
  }

  Color _getMatchColor(int p) {
    if (p >= 85) return AppTheme.successColor;
    if (p >= 70) return const Color(0xFFF59E0B);
    return AppTheme.textSecondary;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.diversity_3_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          const Text('No Matching Events',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            'Create a task and your assistant will find relevant event circles.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
