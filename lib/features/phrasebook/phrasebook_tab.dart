import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/features/library/library_providers.dart';
import 'package:solara/features/phrasebook/category_detail_screen.dart';

/// Situational Phrasebook & Mini-Dialogues Sub-Tab displaying all 10 categories
/// with distinct icons, phrase counts, and completed dialogue counts.
class PhrasebookTab extends ConsumerWidget {
  const PhrasebookTab({super.key});

  static IconData iconForCategory(String categoryId) {
    switch (categoryId) {
      case 'airport_travel':
        return Icons.flight_takeoff_rounded;
      case 'restaurants_cafes':
        return Icons.restaurant_menu_rounded;
      case 'birthdays_celebrations':
        return Icons.cake_rounded;
      case 'living_room_home':
        return Icons.weekend_rounded;
      case 'bedroom_daily_routine':
        return Icons.bed_rounded;
      case 'bathroom_personal_care':
        return Icons.shower_rounded;
      case 'shopping_bargaining':
        return Icons.shopping_bag_rounded;
      case 'socializing_small_talk':
        return Icons.forum_rounded;
      case 'emergencies_pharmacy':
        return Icons.local_pharmacy_rounded;
      case 'work_university':
        return Icons.work_outline_rounded;
      default:
        return Icons.translate_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.solaraColors;
    final catsAsync = ref.watch(phraseCategoriesProvider);

    return catsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (categories) {
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.05,
          ),
          itemCount: categories.length,
          itemBuilder: (context, idx) {
            final cat = categories[idx];
            final allDlgsDone = cat.dialogueCount > 0 &&
                cat.completedDialogues >= cat.dialogueCount;
            return SolaraCard(
              padding: const EdgeInsets.all(14),
              borderColor: allDlgsDone
                  ? palette.mastery.withValues(alpha: 0.5)
                  : palette.border,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CategoryDetailScreen(
                      categoryId: cat.id,
                      categoryTitle: cat.title,
                    ),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: palette.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          iconForCategory(cat.id),
                          color: palette.accent,
                          size: 22,
                        ),
                      ),
                      const Spacer(),
                      if (allDlgsDone)
                        Icon(
                          Icons.check_circle_rounded,
                          color: palette.mastery,
                          size: 18,
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SolaraTypography.latin(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${cat.phraseCount} phrases · ${cat.completedDialogues}/${cat.dialogueCount} roleplays',
                        style: SolaraTypography.latin(
                          fontSize: 11.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
