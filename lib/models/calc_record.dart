class CalcRecord {
  final int? id; // null saat belum disimpan ke database
  final String type;
  final String title;
  final String detail;
  final String result;
  final String note;
  final DateTime createdAt;

  const CalcRecord({
    this.id,
    required this.type,
    required this.title,
    this.detail = '',
    required this.result,
    this.note = '',
    required this.createdAt,
  });

  static const List<String> types = [
    'Kalkulator',
    'Konversi',
    'BMI',
    'Diskon',
    'Lainnya',
  ];

  // Objek -> Map (untuk disimpan ke SQLite)
  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'title': title,
        'detail': detail,
        'result': result,
        'note': note,
        'created_at': createdAt.toIso8601String(),
      };

  // Map -> objek (saat membaca dari SQLite)
  factory CalcRecord.fromMap(Map<String, dynamic> map) => CalcRecord(
        id: map['id'] as int?,
        type: map['type'] as String,
        title: map['title'] as String,
        detail: map['detail'] as String,
        result: map['result'] as String,
        note: map['note'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}