class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime? dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final int? categoryId;
  final String? category;
  final DateTime? updatedAt;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.dueDate,
    required this.priority,
    required this.status,
    this.categoryId,
    this.category,
    this.updatedAt,
  });

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    int? categoryId,
    String? category,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : null,
      priority: TaskPriority.values.firstWhere(
        (e) =>
            e.name.toLowerCase() ==
            (json['priority'] ?? 'medium').toString().toLowerCase(),
        orElse: () => TaskPriority.medium,
      ),
      status: TaskStatus.values.firstWhere((e) {
        final statusName = e.name.toLowerCase();
        final jsonStatus = (json['status'] ?? 'pending')
            .toString()
            .toLowerCase();

        // Handle mapping from API status to enum
        if (jsonStatus == 'in_progress') return statusName == 'inprogress';
        if (jsonStatus == 'inprogress') return statusName == 'inprogress';
        if (jsonStatus == 'completed') return statusName == 'completed';
        if (jsonStatus == 'pending') return statusName == 'pending';

        return statusName == jsonStatus;
      }, orElse: () => TaskStatus.pending),
      categoryId: json['category_id'] is String
          ? int.parse(json['category_id'])
          : json['category_id'],
      category: json['category'],
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'priority': priority.name.toLowerCase(),
      'status': status.name.toLowerCase(),
      'category_id': categoryId,
      'category': category,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    final json = <String, dynamic>{
      'title': title,
      'description': description,
      'priority': priority.name.toLowerCase(),
      'status': _mapStatusToApi(status),
    };

    // Only add non-null values
    if (dueDate != null) {
      json['due_date'] = dueDate!.toIso8601String();
    }
    if (categoryId != null) {
      json['category_id'] = categoryId;
    }

    return json;
  }

  Map<String, dynamic> toUpdateJson() {
    final json = <String, dynamic>{
      'title': title,
      'description': description,
      'priority': priority.name.toLowerCase(),
      'status': _mapStatusToApi(status),
    };

    // Only add non-null values
    if (dueDate != null) {
      json['due_date'] = dueDate!.toIso8601String();
    }
    if (categoryId != null) {
      json['category_id'] = categoryId;
    }

    return json;
  }

  String _mapStatusToApi(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return 'pending';
      case TaskStatus.inProgress:
        return 'in_progress';
      case TaskStatus.completed:
        return 'completed';
    }
  }
}

enum TaskPriority { low, medium, high, urgent }

enum TaskStatus { pending, inProgress, completed }

extension TaskPriorityExtension on TaskPriority {
  String get name {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.urgent:
        return 'Urgent';
    }
  }

  int get value {
    switch (this) {
      case TaskPriority.low:
        return 1;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.high:
        return 3;
      case TaskPriority.urgent:
        return 4;
    }
  }
}

extension TaskStatusExtension on TaskStatus {
  String get name {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
    }
  }
}
