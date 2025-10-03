class Note {
  String id;
  String title;
  String mood;
  String? imageBase64;

  Note({
    required this.id,
    required this.title,
    required this.mood,
    this.imageBase64,
  });

  Note copyWith({
    String? id,
    String? title,
    String? mood,
    String? imageBase64,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    mood: mood ?? this.mood,
    imageBase64: imageBase64 ?? this.imageBase64,
  );

  factory Note.fromJson(Map<String, dynamic> obj) => Note(
    id: (obj['id'] ?? '').toString(),
    title: (obj['title'] ?? '').toString(),
    mood: (obj['mood'] ?? '').toString(),
    imageBase64: obj['imageBase64']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'mood': mood,
    'imageBase64': imageBase64,
  };
}
