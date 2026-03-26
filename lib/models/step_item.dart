import 'product.dart';

class StepItem {
  final String id;
  final int order;
  final String title;
  final String instruction;
  final Product product;
  final int durationSeconds;
  bool isCompleted;

  StepItem({
    required this.id,
    required this.order,
    required this.title,
    required this.instruction,
    required this.product,
    this.durationSeconds = 60,
    this.isCompleted = false,
  });

  StepItem copyWith({
    String? id,
    int? order,
    String? title,
    String? instruction,
    Product? product,
    int? durationSeconds,
    bool? isCompleted,
  }) {
    return StepItem(
      id: id ?? this.id,
      order: order ?? this.order,
      title: title ?? this.title,
      instruction: instruction ?? this.instruction,
      product: product ?? this.product,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}