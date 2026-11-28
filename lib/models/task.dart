import '../core/constants.dart';

class Task {
  final String id;
  String name;
  TaskCategory category;
  int estimatedPomodoros;
  int completedPomodoros;
  bool isCompleted;
  final DateTime createdAt;
  DateTime? completedAt;
  TaskPriority priority;
  DateTime? dueDate;
  bool completionCounted;

  Task({
    required this.id,
    required this.name,
    this.category = TaskCategory.other,
    this.estimatedPomodoros = 1,
    this.completedPomodoros = 0,
    this.isCompleted = false,
    DateTime? createdAt,
    this.completedAt,
    this.priority = TaskPriority.medium,
    this.dueDate,
    bool? completionCounted,
  })  : createdAt = createdAt ?? DateTime.now(),
        completionCounted = completionCounted ?? isCompleted;

  double get progress {
    if (estimatedPomodoros <= 0) return 0;
    return (completedPomodoros / estimatedPomodoros).clamp(0.0, 1.0);
  }

  int get remainingPomodoros =>
      (estimatedPomodoros - completedPomodoros).clamp(0, estimatedPomodoros);

  void addPomodoro() {
    completedPomodoros++;
    if (completedPomodoros >= estimatedPomodoros) {
      isCompleted = true;
      completedAt = DateTime.now();
    }
  }

  void toggleComplete() {
    isCompleted = !isCompleted;
    if (isCompleted) {
      completedAt = DateTime.now();
    } else {
      completedAt = null;
    }
  }

  // ── JSON Serialization ──

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category.index,
        'estimatedPomodoros': estimatedPomodoros,
        'completedPomodoros': completedPomodoros,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'priority': priority.index,
        'dueDate': dueDate?.toIso8601String(),
        'completionCounted': completionCounted,
      };

  factory Task.fromMap(Map<dynamic, dynamic> map) {
    final isCompleted = map['isCompleted'] as bool? ?? false;
    final catIdx = (map['category'] as num?)?.toInt() ?? 0;
    final priIdx = (map['priority'] as num?)?.toInt() ?? 1;
    return Task(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      category: (catIdx >= 0 && catIdx < TaskCategory.values.length)
          ? TaskCategory.values[catIdx]
          : TaskCategory.other,
      estimatedPomodoros:
          ((map['estimatedPomodoros'] as num?)?.toInt() ?? 1).clamp(1, 100),
      completedPomodoros:
          ((map['completedPomodoros'] as num?)?.toInt() ?? 0).clamp(0, 1000),
      isCompleted: isCompleted,
      createdAt: map['createdAt'] is String
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      completedAt: map['completedAt'] is String
          ? DateTime.tryParse(map['completedAt'] as String)
          : null,
      priority: (priIdx >= 0 && priIdx < TaskPriority.values.length)
          ? TaskPriority.values[priIdx]
          : TaskPriority.medium,
      dueDate: map['dueDate'] is String
          ? DateTime.tryParse(map['dueDate'] as String)
          : null,
      completionCounted: map['completionCounted'] as bool? ?? isCompleted,
    );
  }

  Task copyWith({
    String? name,
    TaskCategory? category,
    int? estimatedPomodoros,
    int? completedPomodoros,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? completionCounted,
  }) =>
      Task(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
        completedPomodoros: completedPomodoros ?? this.completedPomodoros,
        isCompleted: isCompleted ?? this.isCompleted,
        createdAt: createdAt,
        completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
        priority: priority ?? this.priority,
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
        completionCounted: completionCounted ?? this.completionCounted,
      );
}
