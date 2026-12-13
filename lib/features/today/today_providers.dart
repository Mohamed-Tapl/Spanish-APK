import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/data/models/daily_mission.dart';
import 'package:solara/data/models/personal_word.dart';

class TodayDashboardState {
  const TodayDashboardState({
    required this.mission,
    required this.dueCards,
    required this.totalDueCount,
    required this.reviewsDoneToday,
    required this.retryQueueCount,
    required this.dailyReviewCap,
  });

  final DailyMission mission;
  final List<PersonalWord> dueCards;
  final int totalDueCount;
  final int reviewsDoneToday;
  final int retryQueueCount;
  final int dailyReviewCap;
}

final todayDashboardProvider =
    FutureProvider<TodayDashboardState>((ref) async {
  ref.watch(progressRevisionProvider);
  final settings = ref.watch(settingsProvider);
  final missionRepo = ref.watch(dailyMissionRepositoryProvider);
  final srsRepo = ref.watch(srsRepositoryProvider);

  final mission = await missionRepo.getOrCreateTodayMission(
    dailyGoal: settings.dailyWordGoal,
  );
  final dueCards = await srsRepo.getDueReviews(
    dailyReviewCap: settings.dailyReviewCap,
  );
  final totalDue = await srsRepo.getTotalDueCount();
  final doneToday = await srsRepo.getReviewsDoneToday();
  final retryCount = await missionRepo.getRetryQueueCount();

  return TodayDashboardState(
    mission: mission,
    dueCards: dueCards,
    totalDueCount: totalDue,
    reviewsDoneToday: doneToday,
    retryQueueCount: retryCount,
    dailyReviewCap: settings.dailyReviewCap,
  );
});
