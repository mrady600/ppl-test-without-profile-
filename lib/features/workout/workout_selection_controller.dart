import 'package:get/get.dart';
import '../../core/constants/default_exercises.dart';

class WorkoutSelectionController extends GetxController {
  // نوع اليوم: 'Push' | 'Pull' | 'Legs'
  late final String workoutType;

  // قائمة كل التمارين للنوع ده
  final RxList<String> allExercises = <String>[].obs;

  // التمارين المختارة
  final RxSet<String> selected = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    // بنجيب النوع من الـ arguments
    workoutType = Get.arguments as String? ?? 'Push';
    allExercises.assignAll(
      DefaultExercises.allExercises[workoutType] ?? [],
    );
  }

  bool isSelected(String exercise) => selected.contains(exercise);

  void toggle(String exercise) {
    if (selected.contains(exercise)) {
      selected.remove(exercise);
    } else {
      selected.add(exercise);
    }
  }

  void addCustomExercise(String name) {
    if (name.trim().isEmpty) return;
    allExercises.add(name.trim());
    selected.add(name.trim());
  }

  bool get canStart => selected.isNotEmpty;

  void startLogging() {
    if (!canStart) return;
    Get.toNamed('/logging', arguments: {
      'type': workoutType,
      'exercises': selected.toList(),
    });
  }
}