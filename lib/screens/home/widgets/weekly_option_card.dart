import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../../../utils/formatters.dart';
import '../../plans/weekly_plan_option_screen.dart';
import '../../plans/weekly_types.dart';

class WeeklyOptionVM {
  final WeeklyPlanType type;
  final String title;
  final String tagline;
  final int? pricePerWeek; // PKR
  final double rating;
  final String imageUrl;
  final String badgeLabel;
  final Color badgeColor;

  const WeeklyOptionVM({
    required this.type,
    required this.title,
    required this.tagline,
    required this.pricePerWeek,
    required this.rating,
    required this.imageUrl,
    required this.badgeLabel,
    required this.badgeColor,
  });
}

class WeeklyOptionCard extends StatelessWidget {
  final WeeklyOptionVM vm;
  const WeeklyOptionCard({super.key, required this.vm});

  String get priceText => vm.pricePerWeek == null ? 'Varies/week' : '${FM.pkr(vm.pricePerWeek!)}/week';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(
            WeeklyPlanOptionScreen.routeName,
            arguments: WeeklyPlanArgs(type: vm.type),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image + Badge
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      vm.imageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        color: scheme.surfaceContainerHighest,
                        child: Icon(Icons.fastfood, color: scheme.primary),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: vm.badgeColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        vm.badgeLabel,
                        style: TextStyle(
                          color: (vm.badgeColor.computeLuminance() > 0.45) ? Colors.black87 : Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vm.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vm.tagline,
                      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          vm.rating.toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        const Spacer(),
                        Text(
                          priceText,
                          style: TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
