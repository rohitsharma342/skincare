import 'step_item.dart';

class Routine {
  final String id;
  final String name;
  final String skinType;
  final List<String> concerns;
  final String routineType;
  final String duration;
  final List<StepItem> steps;
  final String imageUrl;
  final bool isPublic;
  final DateTime createdAt;
  bool isActive;
  int completedSteps;

  Routine({
    required this.id,
    required this.name,
    required this.skinType,
    required this.concerns,
    required this.routineType,
    required this.duration,
    required this.steps,
    required this.imageUrl,
    this.isPublic = false,
    DateTime? createdAt,
    this.isActive = false,
    this.completedSteps = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  Routine copyWith({
    String? id,
    String? name,
    String? skinType,
    List<String>? concerns,
    String? routineType,
    String? duration,
    List<StepItem>? steps,
    String? imageUrl,
    bool? isPublic,
    DateTime? createdAt,
    bool? isActive,
    int? completedSteps,
  }) {
    return Routine(
      id: id ?? this.id,
      name: name ?? this.name,
      skinType: skinType ?? this.skinType,
      concerns: concerns ?? this.concerns,
      routineType: routineType ?? this.routineType,
      duration: duration ?? this.duration,
      steps: steps ?? this.steps,
      imageUrl: imageUrl ?? this.imageUrl,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      completedSteps: completedSteps ?? this.completedSteps,
    );
  }

  double get progress {
    if (steps.isEmpty) return 0;
    return completedSteps / steps.length;
  }
}