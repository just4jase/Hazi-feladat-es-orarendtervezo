/// Egy órarendi sáv: heti ismétlődő óra (nap + időpont + terem).
class ClassSlot {
  const ClassSlot({
    required this.id,
    required this.subjectId,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    this.room = '',
  });

  final int id;
  final int subjectId;

  /// 1 = hétfő ... 7 = vasárnap (megegyezik a DateTime.weekday értékeivel).
  final int weekday;

  /// Az időpontok a napon belüli percekben (pl. 8:15 -> 495).
  final int startMinutes;
  final int endMinutes;
  final String room;

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'weekday': weekday,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'room': room,
      };

  factory ClassSlot.fromJson(Map<String, dynamic> json) => ClassSlot(
        id: json['id'] as int,
        subjectId: json['subjectId'] as int,
        weekday: json['weekday'] as int,
        startMinutes: json['startMinutes'] as int,
        endMinutes: json['endMinutes'] as int,
        room: json['room'] as String? ?? '',
      );
}