import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/data/models/roadmap_milestone.dart';
import 'package:solara/data/models/study_activity_day.dart';

final roadmapMilestonesProvider =
    FutureProvider<List<RoadmapMilestone>>((ref) async {
  ref.watch(progressRevisionProvider);
  return ref.watch(roadmapRepositoryProvider).getMilestones();
});

final profileAnalyticsProvider = FutureProvider<ProfileAnalytics>((ref) async {
  ref.watch(progressRevisionProvider);
  return ref.watch(analyticsRepositoryProvider).loadAnalytics();
});
