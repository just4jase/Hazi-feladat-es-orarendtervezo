/// Házi feladat / beadandó határidővel.
class Assignment {
  const Assignment({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.deadline,
    this.done = false,
  });

  final int id;
  final int subjectId;
  final String title;
  final DateTime deadline;
  final bool done;

  Assignment copyWith({bool? done}) => Assignment(
        id: id,
        subjectId: subjectId,
        title: title,
        deadline: deadline,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'title': title,
        'deadline': deadline.toIso8601String(),
        'done': done,
      };

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
        id: json['id'] as int,
        subjectId: json['subjectId'] as int,
        title: json['title'] as String,
        deadline: DateTime.parse(json['deadline'] as String),
        done: json['done'] as bool? ?? false,
      );
}