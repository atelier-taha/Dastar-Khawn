// Shared weekly plan types used across Home and Weekly Plan screens.
enum WeeklyPlanType { premium, value, saving, custom }

class WeeklyPlanArgs {
  final WeeklyPlanType type;
  const WeeklyPlanArgs({required this.type});
}