/// Zárthelyi dolgozat (ZH). A [reminderMinutes] mondja meg, mennyivel
/// a ZH előtt érkezzen az értesítés. Az [id] egyben az értesítés azonosítója is.
class Exam {
  const Exam({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.dateTime,
    this.reminderMinutes = 1440,
  });
 
  final int id;
  final int subjectId;
  final String title;
  final DateTime dateTime;
  final int reminderMinutes;
 
  DateTime get reminderTime => dateTime.subtract(Duration(minutes: reminderMinutes));
 
  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'title': title,
        'dateTime': dateTime.toIso8601String(),
        'reminderMinutes': reminderMinutes,
      };
 
  factory Exam.fromJson(Map<String, dynamic> json) => Exam(
        id: json['id'] as int,
        subjectId: json['subjectId'] as int,
        title: json['title'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        reminderMinutes: json['reminderMinutes'] as int? ?? 1440,
      );
}