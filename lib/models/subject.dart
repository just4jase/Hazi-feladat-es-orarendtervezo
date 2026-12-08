/// Egy tantárgy (pl. "Analízis 1"). A színt a paletta indexe adja (lásd utils.dart).
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.colorIndex,
  });

  final int id;
  final String name;
  final int colorIndex;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'colorIndex': colorIndex};

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
        id: json['id'] as int,
        name: json['name'] as String,
        colorIndex: json['colorIndex'] as int,
      );
}